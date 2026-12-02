import SwiftUI

public enum CardAction {
    case none
    case buttonLink(_ label: String, action: () -> Void = {})
}

/// Specifies the padding and spacing behavior of Card content.
public enum CardContentLayout {
    /// Content fills all available space with no padding or spacing.
    case fill
    /// Content with `.medium` padding and overridable spacing.
    case `default`(spacing: CGFloat = .medium)
    /// Content with custom padding and spacing.
    case custom(padding: CGFloat, spacing: CGFloat)
}

/// Visual style for the Card appearance.
///
/// iOS 26 introduced cleaner card styles using system fill colors
/// with no borders or shadows - just subtle filled backgrounds.
///
/// ## Migration Guide
///
/// Migrate from `.bordered` to iOS 26 styles:
///
/// | Old Pattern | New Pattern |
/// |-------------|-------------|
/// | `Card(contentLayout: .fill)` | `Card(contentLayout: .fill, style: .grouped)` |
/// | `Card { }` | `Card(style: .filled) { }` |
/// | `Card(showBorder: false)` | `Card(style: .plain)` or `Card(style: .filled)` |
/// | Cards with Tiles/ListChoice | `Card(contentLayout: .fill, style: .grouped)` |
///
/// - Note: Cards with custom `backgroundColor` for selection states can remain as-is.
///
public enum CardStyle {
    /// Legacy style with border.
    ///
    /// - Important: Migrate to `.filled` or `.grouped` for iOS 26 style.
    ///
    /// **Migration examples:**
    /// ```swift
    /// // Before
    /// Card(contentLayout: .fill) { content }
    ///
    /// // After - for cards containing lists/tiles
    /// Card(contentLayout: .fill, style: .grouped) { content }
    ///
    /// // After - for standard cards with padding
    /// Card(contentLayout: .default(), style: .filled) { content }
    /// ```
    @available(*, deprecated, message: "Migrate to .filled or .grouped for iOS 26 style")
    case bordered

    /// iOS 26+ style using `tertiarySystemFill` - subtle filled background, no border.
    /// Best for: Standard cards on plain backgrounds.
    case filled

    /// iOS 26+ style using `secondarySystemGroupedBackground` for grouped list contexts.
    /// Best for: Cards containing Tiles, ListChoice, or in scrollable list views.
    case grouped

    /// Plain style with no background decoration.
    /// Best for: Cards that need complete transparency or custom styling.
    case plain
}

/// Separates content into sections.
///
/// Card is a wrapping component around a custom content.
///
/// ## iOS 26 Style
/// Use `.filled` or `.grouped` style for modern iOS appearance:
/// ```swift
/// Card(style: .filled) {
///     Text("Content")
/// }
/// ```
///
/// - Important: Component expands horizontally unless prevented by `fixedSize` or `idealSize` modifier.
///
/// ## Native variant
/// `.grouped` and `.filled` use the corner radius of an inset-grouped `List` section on the running
/// iOS (24 pt on iOS 26, 10 pt before), so a card sits next to native lists without a seam. Cards hold
/// content, so they never get Liquid Glass (glass is for controls and navigation).
public struct Card<Content: View>: View {

    @Environment(\.idealSize) var idealSize
    @Environment(\.zuperVariant) private var variant

    let content: Content
    let contentLayout: CardContentLayout
    let contentAlignment: HorizontalAlignment
    let style: CardStyle
    let showBorder: Bool
    let backgroundColor: Color?
    /// Section header and footer (``init(header:footer:contentLayout:contentAlignment:backgroundColor:style:content:)``).
    var header: String = ""
    var footer: String = ""

    @State private var nativeFooters: [NativeSectionFooter] = []

    public var body: some View {
        if variant == .native {
            // A native card is a List / Form section: header above, row messages and the footer below.
            VStack(alignment: .leading, spacing: 0) {
                if header.isEmpty == false {
                    nativeHeader
                        .padding(.horizontal, NativeMetrics.rowInset)
                        .padding(.bottom, NativeMetrics.sectionHeaderSpacing)
                        .padding(.top, -NativeMetrics.sectionHeaderOverlap)
                }
                surface
                    .environment(\.isInNativeSection, true)
                    .onPreferenceChange(NativeSectionFooter.Key.self) { nativeFooters = $0 }
                if nativeFooters.isEmpty == false || footer.isEmpty == false {
                    VStack(alignment: .leading, spacing: NativeMetrics.sectionFooterSpacing) {
                        ForEach(nativeFooters.indices, id: \.self) { index in
                            Text(nativeFooters[index].text, size: .footnote, color: .custom(nativeFooters[index].color))
                                .accessibility(.fieldMessage)
                        }
                        if footer.isEmpty == false {
                            Text(footer, size: .footnote, color: .secondary)
                        }
                    }
                    .padding(.horizontal, NativeMetrics.rowInset)
                    .padding(.top, NativeMetrics.sectionFooterSpacing)
                }
            }
        } else if header.isEmpty && footer.isEmpty {
            surface
        } else {
            VStack(alignment: .leading, spacing: .xSmall) {
                if header.isEmpty == false {
                    Text(header, size: .subheadline, color: .inkNormal, weight: .semibold)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, .medium)
                }
                surface
                if footer.isEmpty == false {
                    Text(footer, size: .footnote, color: .inkNormal)
                        .padding(.horizontal, .medium)
                }
            }
        }
    }

    /// Apple's section header (measured against `List(.insetGrouped)`): `.headline`, secondary, as written on
    /// iOS 26+; uppercase `.footnote` before.
    @ViewBuilder private var nativeHeader: some View {
        Group {
            if #available(iOS 26, *) {
                Text(header, size: .headline, color: .secondary, weight: .semibold)
            } else {
                Text(header, size: .footnote, color: .secondary)
                    .textCase(.uppercase)
            }
        }
        .accessibilityAddTraits(.isHeader)
    }

    private var surface: some View {
        VStack(alignment: contentAlignment, spacing: contentSpacing) {
            content
        }
        .padding(contentInsets)
        .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity, alignment: .leading)
        .background(resolvedBackgroundColor)
        .modifier(CardStyleModifier(style: resolvedStyle, showBorder: showBorder, variant: variant))
        .ignoreScreenLayoutHorizontalPadding()
        // .padding(.horizontal, horizontalInset)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .accessibilityElement(children: .contain)
    }

    /// Horizontal inset based on card style.
    /// iOS 26 styles get 16pt inset, legacy styles stay edge-to-edge.
    private var horizontalInset: CGFloat {
        switch resolvedStyle {
        case .bordered, .plain:
            return 0
        case .filled, .grouped:
            return 20
        }
    }

    // MARK: - Private

    /// Native: the deprecated `.bordered` renders as `.grouped` (its documented migration); iOS has no
    /// bordered card.
    private var resolvedStyle: CardStyle {
        if variant == .native, case .bordered = style { return .grouped }
        return style
    }

    private var resolvedBackgroundColor: Color {
        if let backgroundColor {
            // Native: Zuper's white surface tokens are Apple's card colour (they differ slightly in dark mode);
            // any other colour (selection states) is kept.
            if variant == .native, backgroundColor == .whiteNormal || backgroundColor == .whiteDarker {
                return .secondarySystemGroupedBackground
            }
            return backgroundColor
        }

        switch resolvedStyle {
        case .bordered:
            return .whiteDarker
        case .filled:
            return .tertiarySystemFill
        case .grouped:
            return .secondarySystemGroupedBackground
        case .plain:
            return .clear
        }
    }

    /// Native `.default`: free content inset like a List row (``NativeMetrics/rowInset``, measured vertical inset).
    private var contentInsets: EdgeInsets {
        if variant == .native, case .default = contentLayout {
            let v = NativeMetrics.freeContentVerticalInset, h = NativeMetrics.rowInset
            return EdgeInsets(top: v, leading: h, bottom: v, trailing: h)
        }
        let p = contentPadding
        return EdgeInsets(top: p, leading: p, bottom: p, trailing: p)
    }

    private var contentPadding: CGFloat {
        switch contentLayout {
        case .fill:
            return 0
        case .default:
            return .medium
        case .custom(let padding, _):
            return padding
        }
    }

    private var contentSpacing: CGFloat {
        switch contentLayout {
        case .fill:
            return 0
        case .default(let spacing):
            return spacing
        case .custom(_, let spacing):
            return spacing
        }
    }
}

// MARK: - Card Style Modifier

private struct CardStyleModifier: ViewModifier {
    let style: CardStyle
    let showBorder: Bool
    var variant: ZuperVariant = .zuper

    /// iOS standard card corner radius
    private var iosCornerRadius: CGFloat {
        variant == .native ? Self.nativeSectionCornerRadius : 20
    }

    static var nativeSectionCornerRadius: CGFloat { NativeMetrics.sectionCornerRadius }

    func body(content: Content) -> some View {
        switch style {
        case .bordered:
            content
                .tileBorder(showBorder ? .iOS : .none)
        case .filled, .grouped:
            content
                .clipShape(RoundedRectangle(cornerRadius: iosCornerRadius, style: .continuous))
        case .plain:
            content
        }
    }
}

// MARK: - Inits (Backward Compatible)
public extension Card {

    /// A card with a section header and an optional footer, as a `List` / `Form` section. In `.native` they are
    /// Apple's: `.headline` header on iOS 26+ (uppercase footnote before) and a footnote footer, inset like the
    /// rows. Rows go straight inside (`contentLayout: .fill`).
    init(
        header: String,
        footer: String = "",
        contentLayout: CardContentLayout = .fill,
        contentAlignment: HorizontalAlignment = .leading,
        backgroundColor: Color? = nil,
        style: CardStyle = .grouped,
        @ViewBuilder content: () -> Content
    ) {
        self.init(contentLayout: contentLayout, contentAlignment: contentAlignment, backgroundColor: backgroundColor,
                  style: style, content: content)
        self.header = header
        self.footer = footer
    }

    // PATTERN 1: Custom padding/spacing (most common)
    init(
        contentLayout: CardContentLayout,
        contentAlignment: HorizontalAlignment = .leading,
        showBorder: Bool = true,
        backgroundColor: Color? = nil,
        style: CardStyle = .bordered,
        @ViewBuilder content: () -> Content
    ) {
        self.contentLayout = contentLayout
        self.contentAlignment = contentAlignment
        self.showBorder = showBorder
        self.backgroundColor = backgroundColor
        self.style = style
        self.content = content()
    }

    // PATTERN 2: Simple default
    init(
        style: CardStyle = .bordered,
        @ViewBuilder content: () -> Content
    ) {
        self.contentLayout = .custom(padding: .small, spacing: .small)
        self.contentAlignment = .leading
        self.showBorder = true
        self.backgroundColor = nil
        self.style = style
        self.content = content()
    }

    // PATTERN 3: Fill layout / Border focus
    init(
        showBorder: Bool,
        contentLayout: CardContentLayout = .fill,
        backgroundColor: Color? = nil,
        style: CardStyle = .bordered,
        @ViewBuilder content: () -> Content
    ) {
        self.contentLayout = contentLayout
        self.contentAlignment = .leading
        self.showBorder = showBorder
        self.backgroundColor = backgroundColor
        self.style = style
        self.content = content()
    }

    // PATTERN 4: Background color focus
    init(
        backgroundColor: Color?,
        showBorder: Bool = true,
        contentLayout: CardContentLayout = .default(),
        style: CardStyle = .bordered,
        @ViewBuilder content: () -> Content
    ) {
        self.backgroundColor = backgroundColor
        self.showBorder = showBorder
        self.contentLayout = contentLayout
        self.contentAlignment = .leading
        self.style = style
        self.content = content()
    }

    // PATTERN 5: Content alignment focus
    init(
        contentAlignment: HorizontalAlignment,
        showBorder: Bool = true,
        backgroundColor: Color? = nil,
        contentLayout: CardContentLayout = .default(),
        style: CardStyle = .bordered,
        @ViewBuilder content: () -> Content
    ) {
        self.contentAlignment = contentAlignment
        self.showBorder = showBorder
        self.backgroundColor = backgroundColor
        self.contentLayout = contentLayout
        self.style = style
        self.content = content()
    }
}

// MARK: - Previews
struct CardPreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {

            standalone
                .screenLayout()

            content
                .screenLayout()
            
            ios26Styles
                .screenLayout()

            standaloneIntrinsic
                .padding(.medium)
        }
        .background(Color.screen)
        .previewLayout(.sizeThatFits)
    }

    @ViewBuilder static var content: some View {
        cardWithFillLayoutContent
        cardWithFillLayoutContentNoHeader
        cardWithOnlyCustomContent
        cardWithTiles
        cardMultilineCritical
        clear
        glassEffect
    }

    static var storybook: some View {
        LazyVStack(spacing: .large) {
            standalone
            content
            ios26Styles
        }
    }

    static var standalone: some View {
        Card() {
            contentPlaceholder
            contentPlaceholder
        }
        .previewDisplayName("Standalone (Bordered)")
    }

    // MARK: - iOS 26 Style Previews

    static var ios26Styles: some View {
        VStack(spacing: .medium) {
            Text("iOS 26 Card Styles")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, .medium)

            Card(contentLayout: .default(), style: .filled) {
                SwiftUI.Label("Filled Style", systemImage: "rectangle.fill")
                Text("Uses tertiarySystemFill background")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Card(contentLayout: .default(), style: .grouped) {
                SwiftUI.Label("Grouped Style", systemImage: "rectangle.inset.filled")
                Text("Uses secondarySystemGroupedBackground")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Card(contentLayout: .default(), style: .plain) {
                SwiftUI.Label("Plain Style", systemImage: "rectangle.dashed")
                Text("No background decoration")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Card(contentLayout: .default(), style: .bordered) {
                SwiftUI.Label("Bordered Style (Default)", systemImage: "rectangle")
                Text("Legacy style with border")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .previewDisplayName("iOS 26 Styles")
    }

    static var standaloneIntrinsic: some View {
        HStack(spacing: .medium) {
            Card() {
                intrinsicContentPlaceholder
            }
            .idealSize(horizontal: true, vertical: false)
            
            Card() {
                intrinsicContentPlaceholder
            }
            .idealSize(horizontal: true, vertical: false)
            
            Spacer()
        }
        .previewDisplayName("Standalone Intrinsic width")
    }
    
    static var cardWithFillLayoutContent: some View {
        Card(contentLayout: .fill) {
            contentPlaceholder
            Separator()
            contentPlaceholder
        }
    }
    
    static var cardWithFillLayoutContentNoHeader: some View {
        Card(contentLayout: .fill) {
            contentPlaceholder
            Separator()
            contentPlaceholder
        }
    }

    static var cardWithOnlyCustomContent: some View {
        Card {
            contentPlaceholder
            contentPlaceholder
        }
    }

    static var cardWithTiles: some View {
        Card {
            contentPlaceholder
                .frame(height: 30).clipped()
            Tile("Tile")

            TileGroup {
                Tile("Tile in TileGroup 1")
                Tile("Tile in TileGroup 2")
            }

            TileGroup {
                Tile("Tile in TileGroup 1 (fixed)")
                Tile("Tile in TileGroup 2 (fixed)")
            }
            .fixedSize(horizontal: true, vertical: false)

            ListChoice("ListChoice 1")
                .padding(.trailing, -.medium)
            ListChoice("ListChoice 2")
                .padding(.trailing, -.medium)
            contentPlaceholder
                .frame(height: 30).clipped()
        }
    }

    static var cardMultilineCritical: some View {
        Card(showBorder: true) {
            VStack {
                Text("Title 1")
                Text("Title 2")
            }
        }
        .padding(.horizontal, 10)
    }

    static var clear: some View {
        Card(
            showBorder: true,
            contentLayout: .fill,
            backgroundColor: .clear
        ) {
            VStack(spacing: 0) {
                ListChoice("ListChoice")
                ListChoice("ListChoice", description: "ListChoice description", icon: .alertCircle, showSeparator: false)
            }
            .padding(.top, .xSmall)
        }
    }

    static var glassEffect: some View {
        Card(showBorder: false, backgroundColor: .clear) {
            contentPlaceholder
            contentPlaceholder
        }
        .cardGlassEffect()
        .previewDisplayName("Glass Effect (iOS 26+)")
    }

    static var snapshot: some View {
        standalone
            .screenLayout()
            .background(Color.screen)
    }

    /// Cases added in 4.0.0 (IOS-4997): each style holding rows, on a grouped background.
    static var additions: some View {
        VStack(spacing: .large) {
            Card(contentLayout: .fill, style: .grouped) {
                VStack(alignment: .leading, spacing: .small) {
                    KeyValue("Roof type", value: "Asphalt shingle")
                    Separator()
                    KeyValue("Survey date", value: "Dec 4, 2026 at 10:30 AM")
                }
                .padding(.medium)
            }
            Card(contentLayout: .default(), style: .filled) {
                Text("Filled card", size: .body)
            }
            Card(contentLayout: .default(), style: .plain) {
                Text("Plain card", size: .body)
            }
        }
        .padding(.medium)
    }
}

struct CardDynamicTypePreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            content
                .environment(\.sizeCategory, .extraSmall)
                .previewDisplayName("Dynamic Type - XS")

            content
                .environment(\.sizeCategory, .accessibilityExtraLarge)
                .previewDisplayName("Dynamic Type - XL")
        }
        .previewLayout(.sizeThatFits)
    }

    @ViewBuilder static var content: some View {
        CardPreviews.snapshot
    }
}
