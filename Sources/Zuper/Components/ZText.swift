import SwiftUI

/// Renders text blocks in styles to fit the purpose.
///
/// Can contain html formatted text that will be rendered as interactive ``TextLink`` layer.
///
/// - Important: Component has fixed vertical size.
/// Native variant: plain text uses the system text style (Apple's Dynamic Type curve); HTML text keeps
/// its `UIFontMetrics` scaling. Colours become the semantic label colours, links the tint (``TextLink``).
public struct ZText: View {
    
    @Environment(\.sizeCategory) var sizeCategory
    @Environment(\.zuperVariant) private var variant
    
    let content: String
    let size: Size
    let color: Color?
    let weight: Font.Weight
    let lineSpacing: CGFloat?
    let alignment: TextAlignment
    let accentColor: UIColor
    let linkColor: TextLink.Color
    let linkAction: TextLink.Action
    private(set) var isSelectable = false
    let kerning: CGFloat
    let strikethrough: Bool
    
    public var body: some View {
        if content.isEmpty == false {
            text(sizeCategory: sizeCategory)
                .lineSpacing(lineSpacing ?? 0)
                .multilineTextAlignment(alignment)
                .fixedSize(horizontal: false, vertical: true)
                .overlay(selectableText)
                .accessibility(removeTraits: showTextLinks ? .isStaticText : [])
                .accessibility(hidden: showTextLinks)
                .overlay(textLinks)
        }
    }

    @ViewBuilder var textLinks: some View {
        if showTextLinks {
            GeometryReader { geometry in
                TextLink(content: textLinkContent, bounds: geometry.size, color: linkColor) { url, text in
                    HapticsProvider.sendHapticFeedback(.light(0.5))
                    linkAction(url, text)
                }
                .accessibility(addTraits: .isLink)
                .accessibility(label: .init(content))
            }
        }
    }

    @ViewBuilder var selectableText: some View {
        if isSelectable {
            GeometryReader { geometry in
                SelectableLabelWrapper(text: attributedText.string)
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
            }
        }
    }

    func text(sizeCategory: ContentSizeCategory) -> SwiftUI.Text {
        if content.containsHtmlFormatting {
            return textContent {
                SwiftUI.Text(attributedText)
            }
        } else {
            let plain = textContent {
                plainTextContent {
                    SwiftUI.Text(verbatim: content)
                }
            }
            if variant == .native, let font = size.nativeFont(weight: weight) {
                return plain.font(font)
            }
            return plain
                .zuperFont(
                    size: size.value,
                    weight: weight,
                    style: size.textStyle,
                    sizeCategory: sizeCategory
                )
        }
    }

    func textContent(@ViewBuilder content: () -> SwiftUI.Text) -> SwiftUI.Text {
        content()
            .strikethrough(strikethrough, color: foregroundColor.map(SwiftUI.Color.init))
            .kerning(kerning)
    }

    func plainTextContent(@ViewBuilder content: () -> SwiftUI.Text) -> SwiftUI.Text {
        if let foregroundColor = foregroundColor {
            return content()
                .foregroundColor(SwiftUI.Color(foregroundColor))
        } else {
            return content()
        }
    }

    var showTextLinks: Bool {
        content.containsHtmlFormatting && content.containsTextLinks
    }

    var textLinkContent: NSAttributedString {
        TagAttributedStringBuilder.all.attributedStringForLinks(
            content,
            fontSize: attributedTextScaledSize,
            fontWeight: weight,
            textStyle: size.uiTextStyle,
            lineSpacing: lineSpacing,
            alignment: alignment
        )
    }

    var foregroundColor: UIColor? {
        variant == .native ? color?.nativeUIValue : color?.uiValue
    }

    var attributedText: NSAttributedString {
        TagAttributedStringBuilder.all.attributedString(
            content,
            fontSize: attributedTextScaledSize,
            fontWeight: weight,
            textStyle: size.uiTextStyle,
            lineSpacing: lineSpacing,
            color: foregroundColor,
            linkColor: .clear,
            accentColor: accentColor
        )
    }

    /// Returns the base font size for attributed text.
    /// Note: UIFontMetrics handles Dynamic Type scaling in UIFont.zuper(),
    /// so we pass the base size without manual sizeCategory.ratio multiplication
    /// to avoid double scaling.
    var attributedTextScaledSize: CGFloat {
        size.value
    }
}

public extension ZText {
    typealias Size = TextSize
    typealias Color = TextColor
}

// MARK: - Inits
public extension ZText {
    
    /// Creates Zuper Text component that displays a string literal.
    ///
    /// - Parameters:
    ///   - content: String to display. Supports html formatting tags `<strong>`, `<u>`, `<ref>`, `<a href>` and `<applink>`.
    ///   - size: Font size.
    ///   - color: Font color. Can be set to `nil` and specified later using `.foregroundColor()` modifier.
    ///   - weight: Base font weight (overridable by formatting).
    ///   - lineSpacing: Distance in points between the bottom of one line fragment and the top of the next.
    ///   - alignment: Horizontal multi-line alignment.
    ///   - accentColor: Color for `<ref>` formatting tag.
    ///   - linkColor: Color for `<a href>` and `<applink>` formatting tag.
    ///   - linkAction: Handler for any detected TextLink tap action.
    ///   - kerning: Additional spacing between characters.
    ///   - strikethrough: Determines if strikethrough should be applied.
    init(
        _ content: String,
        size: Size = .subheadline,  // 15pt - Minimal change from old .normal (14pt)
        color: Color? = .inkDark,
        weight: Font.Weight = .regular,
        lineSpacing: CGFloat? = nil,
        alignment: TextAlignment = .leading,
        accentColor: UIColor? = nil,
        linkColor: TextLink.Color = .primary,
        strikethrough: Bool = false,
        kerning: CGFloat = 0,
        linkAction: @escaping TextLink.Action = { _, _ in }
    ) {
        self.content = content
        self.size = size
        self.color = color
        self.weight = weight
        self.lineSpacing = lineSpacing
        self.alignment = alignment
        self.accentColor = accentColor ?? color?.uiValue ?? .inkDark
        self.linkColor = linkColor
        self.strikethrough = strikethrough
        self.kerning = kerning
        self.linkAction = linkAction
    }

    /// `isSelectable` is deprecated (IOS-4997 review 3/33): it overlays a UIKit label with the deprecated
    /// `UIMenuController`, whose Copy bubble is misplaced on iOS 17 / 26. SwiftUI's `.textSelection(.enabled)`
    /// gives the system menu on every iOS (and word selection, Look Up, Translate on iOS 27).
    @available(*, deprecated, message: "isSelectable is deprecated. Plain text: use Text(_:size:color:weight:).textSelection(.enabled). Text with <ref> formatting: drop isSelectable and add .textSelection(.enabled).")
    init(
        _ content: String,
        size: Size = .subheadline,
        color: Color? = .inkDark,
        weight: Font.Weight = .regular,
        lineSpacing: CGFloat? = nil,
        alignment: TextAlignment = .leading,
        accentColor: UIColor? = nil,
        linkColor: TextLink.Color = .primary,
        isSelectable: Bool,
        strikethrough: Bool = false,
        kerning: CGFloat = 0,
        linkAction: @escaping TextLink.Action = { _, _ in }
    ) {
        self.init(content, size: size, color: color, weight: weight, lineSpacing: lineSpacing, alignment: alignment,
                  accentColor: accentColor, linkColor: linkColor, strikethrough: strikethrough, kerning: kerning,
                  linkAction: linkAction)
        self.isSelectable = isSelectable
    }
}

extension TextAlignment {
    
    public init(_ horizontalAlignment: HorizontalAlignment) {
        switch horizontalAlignment {
        case .leading:      self = .leading
        case .center:       self = .center
        case .trailing:     self = .trailing
        default:            self = .center
        }
    }
}

// MARK: - TextRepresentable
extension ZText: TextRepresentable {
    
    public func swiftUIText(sizeCategory: ContentSizeCategory) -> SwiftUI.Text? {
        if content.isEmpty { return nil }
        
        return text(sizeCategory: sizeCategory)
    }
}

// MARK: - Previews
struct TextPreviews: PreviewProvider {
    
    static let multilineText = "Text with multiline content \n with no formatting or text links"
    static let multilineFormattedText = "Text with <ref>formatting</ref>,<br> <u>multiline</u> content <br> and <a href=\"...\">text link</a>"
    
    static var previews: some View {
        PreviewWrapper {
            standalone
            storybook
            sizes
            multiline
            custom
            attributedTextSnapshots
            attributedTextInteractive
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var standalone: some View {
        VStack {
            Text("Plain text with no formatting",size: .callout)
            Text("Plain text with no formatting",size: .subheadline)
            Text("Plain text with no formatting",size: .caption)
        }.previewDisplayName("Standalone")
    }
    
    @ViewBuilder static var storybook: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Group {
                Text("Plain text with no formatting")
                Text("Selectable text (on long tap)").textSelection(.enabled)
                ZText("Text <ref>*</ref>", accentColor: .redNormal)
                Text("Text with strikethrough and kerning", strikethrough: true, kerning: 6)
            }
            .border(Color.cloudDark, width: .hairline)
            
            Text(multilineText, color: .custom(.greenDark), alignment: .trailing)
                .background(Color.greenLight)
            Text(multilineText, color: nil, alignment: .trailing)
                .foregroundColor(.blueDark)
                .background(Color.blueLight)
            ZText(multilineFormattedText, color: .custom(.greenDark), alignment: .trailing, accentColor: .orangeDark)
                .background(Color.greenLight)
            ZText(multilineFormattedText, color: nil, alignment: .trailing, accentColor: .orangeDark)
                .foregroundColor(.blueDark)
                .background(Color.blueLight)
        }
        .previewDisplayName("Colors")
    }
    
    @ViewBuilder static var sizes: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Group {
                text("Text Caption", size: .caption, weight: .regular)
                text("Text Subheadline", size: .subheadline, weight: .regular)
                text("Text Callout", size: .callout, weight: .regular)
                text("Text Title3", size: .title3, weight: .regular)
            }

            Separator()

            Group {
                text("Text Medium Caption", size: .caption, weight: .medium)
                text("Text Medium Subheadline", size: .subheadline, weight: .medium)
                text("Text Medium Callout", size: .callout, weight: .medium)
                text("Text Medium Title3", size: .title3, weight: .medium)
            }

            Separator()

            Group {
                text("Text Bold Caption", size: .caption, weight: .bold)
                text("Text Bold Subheadline", size: .subheadline, weight: .bold)
                text("Text Bold Callout", size: .callout, weight: .bold)
                text("Text Bold Title3", size: .title3, weight: .bold)
            }
        }
        .previewDisplayName("Sizes")
    }
    
    @ViewBuilder static var multiline: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Group {
                text("Text Caption with a very very very very large and multine content", size: .caption, weight: .regular)
                text("Text Subheadline with a very very very very large and multine content", size: .subheadline, weight: .regular)
                text("Text Callout with a very very very very large and multine content", size: .callout, weight: .regular)
                text("Text Title3 with a very very very very large and multine content", size: .title3, weight: .regular)
            }

            Separator()

            Group {
                text("Text Medium Caption with a very very very very large and multine content", size: .caption, weight: .medium)
                text("Text Medium Subheadline with a very very very very large and multine content", size: .subheadline, weight: .medium)
                text("Text Medium Callout with a very very very very large and multine content", size: .callout, weight: .medium)
                text("Text Medium Title3 with a very very very very large and multine content", size: .title3, weight: .medium)
            }

            Separator()

            Group {
                text("Text Bold Caption with a very very very very large and multine content", size: .caption, weight: .bold)
                text("Text Bold Subheadline with a very very very very large and multine content", size: .subheadline, weight: .bold)
                text("Text Bold Callout with a very very very very large and multine content", size: .callout, weight: .bold)
                text("Text Bold Title3 with a very very very very large and multine content", size: .title3, weight: .bold)
            }
        }
        .previewDisplayName("Multiline")
    }
    
    static var custom: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Group {
                ZText("Text custom size", size: .custom(5))
                ZText("Text custom size", size: .custom(21))
                
                ZText("Text <strong>formatted</strong> custom size", size: .custom(5))
                ZText("Text <strong>formatted</strong> custom size", size: .custom(21))
                
                ZText("Text <applink1>TextLink</applink1> custom size", size: .custom(5))
                ZText("Text <applink1>TextLink</applink1> custom size", size: .custom(21))
                Separator()
            }
            
            Group {
                Text("Text Normal - Undefined color, modified to Blue", size: .normal, color: nil)
                    .foregroundColor(.blueNormal)
                    .foregroundColor(.redNormal)
                Text("Text Normal - InkNormal color", size: .normal, color: .inkNormal)
                    .foregroundColor(.blueNormal)
                    .foregroundColor(.redNormal)
                Text("Text Normal - Custom color", size: .normal, color: .custom(.productDark))
                    .foregroundColor(.blueNormal)
                    .foregroundColor(.redNormal)
                
                Separator()
            }
            
            Group {
                Text("Text Normal, M")
                    .environment(\.sizeCategory, .medium)
                Text("Text Normal, XS")
                    .environment(\.sizeCategory, .extraSmall)
                Text("Text Normal, XXXL")
                    .environment(\.sizeCategory, .accessibilityExtraExtraExtraLarge)
            }
        }
        .previewLayout(.sizeThatFits)
        .previewDisplayName("Custom")
    }
    
    static var snapshotsSizing: some View {
        VStack(spacing: .medium) {
            standalone
                .border(Color.cloudDark, width: .hairline)
            storybook
        }
    }
    
    static var attributedTextInteractive: some View {
        StateWrapper(initialState: (0.7, 0.7, 0.7)) { state in
            ScrollView {
                VStack(alignment: .leading, spacing: .medium) {
                    ZText(
                        """
                        An <ref>attributed text</ref> that can contain <a href="https://kiwi.com">multiple</a> \
                        HTML <a href="https://www.apple.com">links</a> with \
                        <u>underline</u> and <strong>strong</strong> support.
                        """,
                        accentColor: .redNormal
                    )
                    .border(Color.cloudDark, width: .hairline)
                    .padding(.trailing, 200 * (1 - state.wrappedValue.0))
                    
                    Slider(
                        value: Binding<Double>(get: { state.wrappedValue.0 }, set: { state.wrappedValue.0 = $0 }),
                        in: 0...1
                    )
                    
                    ZText(
                        """
                        An <ref>attributed text</ref> that can contain <a href="https://kiwi.com">multiple</a> \
                        HTML <a href="https://www.apple.com">links</a> with \
                        <u>underline</u> and <strong>strong</strong> support.
                        """,
                        size: .custom(12),
                        color: .custom(.blueLightActive),
                        weight: .bold,
                        accentColor: .blueNormal
                    )
                    .border(Color.cloudNormal)
                    .padding(.leading, 200 * (1 - state.wrappedValue.1))
                    
                    Slider(
                        value: Binding<Double>(get: { state.wrappedValue.1 }, set: { state.wrappedValue.1 = $0 }),
                        in: 0...1
                    )
                    
                    Text(
                        """
                        A normal basic very very long text that contains no tags or links.
                        """
                    )
                    .border(Color.cloudNormal)
                    .padding(.trailing, 200 * (1 - state.wrappedValue.2))
                    
                    Slider(
                        value: Binding<Double>(get: { state.wrappedValue.2 }, set: { state.wrappedValue.2 = $0 }),
                        in: 0...1
                    )
                    
                    Text(
                        """
                        Line limit is set to <ref>2</ref>.
                        An <ref>attributed text</ref> that can contain <a href="https://kiwi.com">multiple</a> \
                        HTML <a href="https://www.apple.com">links</a> with \
                        <u>underline</u> and <strong>strong</strong> support.
                        """,
                        size: .custom(22),
                        color: .inkNormal,
                        weight: .bold
                    )
                    .lineLimit(2)
                    .border(Color.cloudNormal)
                }
            }
            .previewDisplayName("Live Preview")
            .previewLayout(.sizeThatFits)
        }
    }
    
    static var attributedTextSnapshots: some View {
        VStack(alignment: .leading, spacing: .medium) {
            ZText("An <ref>attributed</ref> text <a href=\"..\">link</a>", accentColor: .orangeNormal)
                .border(Color.cloudDark)
            
            Text(
                """
                Custom line height set to 12pt.
                Custom line height set to 12pt.
                Custom line height set to 12pt.
                """,
                lineSpacing: .small
            )
            
            Text(
                """
                <b>Custom line height</b> set to 12pt.
                <b>Custom line height</b> set to 12pt.
                <b>Custom line height</b> set to 12pt.
                """,
                lineSpacing: .small
            )
        }
        .previewDisplayName("Attributed Text")
        .previewLayout(.sizeThatFits)
    }
    
    static var snapshot: some View {
        storybook
            .padding(.medium)
    }
    
    @ViewBuilder static func text(_ content: String, size: TextSize, weight: Font.Weight) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: .small) {
            Text(content, size: size, weight: weight)
            Spacer()
            Text("\(Int(size.value))/\(Int(size.lineHeight))", color: .inkNormal, weight: .medium)
        }
    }
}

struct TextDynamicTypePreviews: PreviewProvider {
    
    static var previews: some View {
        PreviewWrapper {
            content
                .environment(\.sizeCategory, .extraSmall)
                .previewDisplayName("Dynamic Type - XS")
            content
                .environment(\.sizeCategory, .accessibilityExtraLarge)
                .previewDisplayName("Dynamic Type - XL")
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    @ViewBuilder static var content: some View {
        HStack(alignment: .top, spacing: 0) {
            Group {
                Text("M")
                Text("<strong>M</strong>")
                Text("<a href=\"..\">M</a>")
            }
            .border(Color.cloudDark, width: .hairline)
        }
        
        TextPreviews.storybook
    }
}
