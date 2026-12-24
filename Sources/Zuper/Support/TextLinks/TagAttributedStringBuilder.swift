import UIKit
import SwiftUI

// Duplicate of TagAttributedStringBuilder in SharedUI with slight alterations.
@available(iOS, deprecated: 15.0, message: "Will be replaced with a native markdown-enabled Text component")
final class TagAttributedStringBuilder {

    enum Tag: Equatable, CaseIterable {
        case anchor
        case applink
        case bold
        case strong
        case underline
        case linebreak
        case ref
    }

    let tagFinder: TagAttributedStringBuilderTagFinder

    static var all: TagAttributedStringBuilder {
        .init(tagFinder: TagAttributedStringBuilderTagFinder(tags: Tag.allCases))
    }

    init(tagFinder: TagAttributedStringBuilderTagFinder) {
        self.tagFinder = tagFinder
    }

    func attributedString(
        _ string: String,
        textAttributes: [NSAttributedString.Key: Any],
        tagTextAttributes: [Tag: [NSAttributedString.Key: Any]]
    ) -> NSAttributedString {

        let attributedString = NSMutableAttributedString(string: string)

        attributedString.addAttributes(textAttributes, range: NSRange(location: 0, length: string.utf16.count))

        // IOS-638: keep going only while a pass replaced at least one tag.
        // The old exit, "until no tag is left", never came when a tag matched but could not be converted
        // (an <a> whose href is not a valid URL, e.g. `<a href="http://[">`, or a <ref> without an accent
        // colour): that tag stays in the text, so every pass found it again and the main thread spun forever.
        // Seen as a full app freeze on a job's Details tab (custom field with a broken link).
        // Every successful replacement makes the string shorter, so this loop always ends.
        var didReplace = false

        repeat {
            didReplace = false
            let results = tagFinder.innermostResults(for: attributedString.string)

            results.sorted(by: \.ranges[0].lowerBound).reversed().forEach { result in

                let tag = result.tag

                guard let tagAttributedString = tag.attributedString(
                    from: result,
                    currentAttributedString: NSAttributedString(attributedString: attributedString),
                    textAttributes: textAttributes,
                    tagTextAttributes: tagTextAttributes[tag] ?? [:]
                )
                else {
                    return
                }

                let nsRange = NSRange(result.ranges[0], in: result.input)
                attributedString.replaceCharacters(in: nsRange, with: tagAttributedString)
                didReplace = true
            }

        } while didReplace

        return attributedString
    }

    func attributedString(
        _ string: String,
        fontSize: CGFloat,
        fontWeight: Font.Weight = .regular,
        textStyle: UIFont.TextStyle = .body,
        lineSpacing: CGFloat?,
        color: UIColor? = nil,
        linkColor: UIColor? = nil,
        accentColor: UIColor? = nil
    ) -> NSAttributedString {
        var textAttributes: [NSAttributedString.Key: Any] = [:]

        if let lineSpacing = lineSpacing {
            let titleParagraphStyle = NSMutableParagraphStyle()
            titleParagraphStyle.lineSpacing = lineSpacing
            textAttributes[.paragraphStyle] = titleParagraphStyle
        }

        textAttributes[.font] = UIFont.zuper(size: fontSize, weight: fontWeight.uiKit, textStyle: textStyle)
        textAttributes[.foregroundColor] = color

        var linksAttributes: [NSAttributedString.Key: Any] = [:]
        linksAttributes[.underlineStyle] = NSUnderlineStyle.single.rawValue
        linksAttributes[.foregroundColor] = linkColor

        var refAttributes: [NSAttributedString.Key: Any] = [:]
        refAttributes[.foregroundColor] = accentColor

        return attributedString(
            string,
            textAttributes: textAttributes,
            tagTextAttributes: [.anchor: linksAttributes, .applink: linksAttributes, .ref: refAttributes]
        )
    }

}

struct TagAttributedStringBuilderTagFinder {

    struct Result: Equatable {
        let input: String
        let tag: TagAttributedStringBuilder.Tag
        let ranges: [Range<String.Index>]
    }

    let tags: [TagAttributedStringBuilder.Tag]

    /// IOS-638: the tag expressions are compiled once per app run and shared.
    /// Before, `hasMatches` and `innermostResults` compiled all of them on every call, and `ZText.body` calls
    /// `hasMatches` (through `containsHtmlFormatting`) on every render. A list of texts re-measured by a lazy
    /// stack compiled hundreds of expressions on the main thread: Sentry "App Hanging for at least 2000 ms"
    /// with `NSRegularExpression.init` under `ZText.body` (ZUPER-IOS-329 / 4H6).
    /// `NSRegularExpression` is immutable and safe to share between threads.
    private static let expressions: [TagAttributedStringBuilder.Tag: NSRegularExpression] = Dictionary(
        uniqueKeysWithValues: TagAttributedStringBuilder.Tag.allCases.map { tag in
            do {
                return (tag, try NSRegularExpression(pattern: tag.pattern))
            } catch {
                fatalError("Invalid pattern for \(tag): \(tag.pattern)")
            }
        }
    )

    /// Every tag pattern starts with "<", so text without one cannot hold a tag and needs no regular expression.
    /// Most texts are plain, so this skips the expensive part for nearly every render.
    /// Checked on UTF-8 bytes, not `Character`s: "<" followed by a combining mark is a different `Character`,
    /// and a `Character` check would miss it while the expressions (which work on UTF-16) would not.
    private static func mayContainTag(_ input: String) -> Bool {
        input.utf8.contains(UInt8(ascii: "<"))
    }

    func hasMatches(for input: String) -> Bool {
        guard Self.mayContainTag(input) else { return false }

        // IOS-638: stop at the first match; this answers yes / no on every `ZText` render.
        let range = NSRange(location: 0, length: input.utf16.count)
        return tags.contains { tag in Self.expressions[tag]?.firstMatch(in: input, range: range) != nil }
    }

    func innermostResults(for input: String) -> [Result] {
        guard Self.mayContainTag(input) else { return [] }

        let range = NSRange(location: 0, length: input.utf16.count)

        // In `tags` order, so results come out in the same order as before the expressions were shared.
        let matches = tags.flatMap { tag in
            (Self.expressions[tag]?.matches(in: input, range: range) ?? []).map { (tag, $0) }
        }

        let results = matches.map { match in Result(input: input, tag: match.0, textCheckingResult: match.1) }
        let allRanges = results.map(\.ranges[0])

        return results.filter { result in allRanges.filter({ result.ranges[0].contains($0) }).count == 1 }
    }
}

public extension String {

    var containsHtmlFormatting: Bool {
        TagAttributedStringBuilder.all.tagFinder.hasMatches(for: self)
    }
}

private extension TagAttributedStringBuilder.Tag {

    var pattern: String {
        switch self {
            case .anchor:       return "<a.+?href=['|\"](.+?)['|\"].*?>(.+?)</a>"
            case .applink:      return "<(applink\\d+)>(.+?)</applink\\d+>"
            case .bold:         return "<b>(.+?)</b>"
            case .strong:       return "<strong>(.+?)</strong>"
            case .underline:    return "<u>(.+?)</u>"
            case .linebreak:    return "</?br/?>"
            case .ref:          return "<ref>(.+?)</ref>"
        }
    }

    func attributedString(
        from result: TagAttributedStringBuilderTagFinder.Result,
        currentAttributedString: NSAttributedString,
        textAttributes: [NSAttributedString.Key: Any],
        tagTextAttributes: [NSAttributedString.Key: Any]
    ) -> NSAttributedString? {

        switch self {
            case .anchor, .applink:
                guard result.ranges.count == 3,
                      let font = textAttributes[.font] as? UIFont
                else {
                    return nil
                }

                guard let url = URL(string: String(result.input[result.ranges[1]])) else { return nil }

                // Use scaled: false because font.pointSize is already UIFontMetrics-scaled
                let attributes = [
                    .link: url,
                    .font: UIFont.zuper(size: font.pointSize, weight: .medium, scaled: false),
                ].merging(tagTextAttributes, uniquingKeysWith: { $1 })

                return stringByAddingAttributes(attributes, to: currentAttributedString, at: result.ranges[2])
            case .bold, .strong:
                guard result.ranges.count == 2 else { return nil }

                let boldFont: UIFont

                if let font = tagTextAttributes[.font] as? UIFont {
                    boldFont = font
                } else if let font = textAttributes[.font] as? UIFont {
                    // Use scaled: false because font.pointSize is already UIFontMetrics-scaled
                    boldFont = .zuper(size: font.pointSize, weight: .bold, scaled: false)
                } else {
                    boldFont = .zuper(size: UIFont.Size.subheadline.cgFloat, weight: .bold)
                }

                return stringByAddingAttributes([.font: boldFont], to: currentAttributedString, at: result.ranges[1])

            case .underline:
                guard result.ranges.count == 2 else { return nil }

                return stringByAddingAttributes(
                    [.underlineStyle: NSUnderlineStyle.single.rawValue],
                    to: currentAttributedString,
                    at: result.ranges[1]
                )
            case .linebreak:
                return NSAttributedString(string: "\n", attributes: textAttributes)

            case .ref:
                guard result.ranges.count == 2,
                      let color = tagTextAttributes[.foregroundColor] as? UIColor,
                      let font = textAttributes[.font] as? UIFont
                else {
                    return nil
                }

                // Use scaled: false because font.pointSize is already UIFontMetrics-scaled
                return stringByAddingAttributes(
                    [.foregroundColor: color, .font: UIFont.zuper(size: font.pointSize, weight: .bold, scaled: false)],
                    to: currentAttributedString,
                    at: result.ranges[1]
                )
        }
    }

    private func stringByAddingAttributes(
        _ attributes: [NSAttributedString.Key: Any],
        to currentAttributedString: NSAttributedString,
        at valueRange: Range<String.Index>
    ) -> NSAttributedString {

        let valueNSRange = NSRange(valueRange, in: currentAttributedString.string)
        let finalAttributedString = NSMutableAttributedString(
            attributedString: currentAttributedString.attributedSubstring(from: valueNSRange)
        )
        let finalStringRange = NSRange(location: 0, length: finalAttributedString.string.utf16.count)
        finalAttributedString.addAttributes(attributes, range: finalStringRange)

        return finalAttributedString
    }
}

private extension TagAttributedStringBuilderTagFinder.Result {

    init(input: String, tag: TagAttributedStringBuilder.Tag, textCheckingResult: NSTextCheckingResult) {
        self.input = input
        self.tag = tag

        ranges = (0..<textCheckingResult.numberOfRanges).compactMap { rangeIndex in
            Range(textCheckingResult.range(at: rangeIndex), in: input)
        }
    }
}

private extension Range {

    func contains(_ range: Range) -> Bool {
        lowerBound <= range.lowerBound && upperBound >= range.upperBound
    }
}

private extension Sequence {

    func sorted<T: Comparable>(by keyPath: KeyPath<Element, T>) -> [Element] {
        sorted { $0[keyPath: keyPath] < $1[keyPath: keyPath] }
    }
}

private extension NSTextAlignment {

    init(_ textAlignment: TextAlignment) {
        switch textAlignment {
            case .leading:      self = .left
            case .center:       self = .center
            case .trailing:     self = .right
        }
    }
}
