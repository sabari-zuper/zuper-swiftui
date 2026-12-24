import XCTest
@testable import Zuper

/// Tag detection and conversion behind `ZText` (IOS-638).
/// The tag expressions are now compiled once and shared, plain text skips them, and conversion stops when a pass
/// replaces nothing. These tests pin the behaviour that must stay the same and the two hangs that must not return.
final class TagFinderTests: XCTestCase {

    private let finder = TagAttributedStringBuilder.all.tagFinder

    func test_plainText_hasNoFormatting() {
        for text in ["", "Plain text", "a < b", "<", "<b>", "<i>italic</i>", "&lt;b&gt;x&lt;/b&gt;", "日本 🚚"] {
            XCTAssertFalse(text.containsHtmlFormatting, text)
            XCTAssertTrue(finder.innermostResults(for: text).isEmpty, text)
        }
    }

    func test_everyTag_isFound() {
        let samples: [(String, TagAttributedStringBuilder.Tag)] = [
            ("<a href=\"https://zuper.co\">x</a>", .anchor), ("<applink1>x</applink1>", .applink),
            ("<b>x</b>", .bold), ("<strong>x</strong>", .strong), ("<u>x</u>", .underline),
            ("x<br>y", .linebreak), ("x<br/>y", .linebreak), ("Label <ref>*</ref>", .ref)
        ]
        for (text, tag) in samples {
            XCTAssertTrue(text.containsHtmlFormatting, text)
            XCTAssertEqual(finder.innermostResults(for: text).map(\.tag), [tag], text)
        }
    }

    func test_nestedTags_areAllReplaced() {
        let result = TagAttributedStringBuilder.all.attributedString(
            "A <strong>b <u>c</u></strong><br>d <ref>*</ref>", fontSize: 15, lineSpacing: nil, accentColor: .red
        )
        XCTAssertEqual(result.string, "A b c\nd *")
    }

    /// `<ref>` without an accent colour cannot be converted. This looped forever before IOS-638.
    func test_tagThatCannotBeConverted_staysInTheText() {
        let result = TagAttributedStringBuilder.all.attributedString(
            "<b>A</b> <ref>*</ref>", fontSize: 15, lineSpacing: nil
        )
        XCTAssertEqual(result.string, "A <ref>*</ref>")
    }

    /// The production case: a job custom field whose link has an invalid address froze the app on its Details tab.
    /// It must return, and the link's text must stay readable.
    func test_anchorWithInvalidURL_doesNotHang() {
        let result = TagAttributedStringBuilder.all.attributedString(
            "See <a href=\"http://[\">manual</a> first", fontSize: 15, lineSpacing: nil
        )
        XCTAssertTrue(result.string.contains("manual"), result.string)
    }

    /// Results keep the order of `tags`, and ranges are right after characters longer than one UTF-16 unit.
    func test_results_keepTagOrderAndRanges() {
        let results = finder.innermostResults(for: "🚚<u>e\u{301}</u><b>日</b><b>x</b>")
        XCTAssertEqual(results.map(\.tag), [.bold, .bold, .underline])
        XCTAssertEqual(results.map { String($0.input[$0.ranges[1]]) }, ["日", "x", "e\u{301}"])
    }

    /// Finder results stay limited to the tags it was made with, although all expressions are shared.
    func test_finder_usesOnlyItsOwnTags() {
        let boldOnly = TagAttributedStringBuilderTagFinder(tags: [.bold])
        XCTAssertTrue(boldOnly.hasMatches(for: "<b>x</b>"))
        XCTAssertFalse(boldOnly.hasMatches(for: "<u>x</u>"))
    }
}
