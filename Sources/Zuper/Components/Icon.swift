import SwiftUI

/// An icon matching Zuper name.
///
/// Native variant: SF Symbols scale with Apple's Dynamic Type curve (`@ScaledMetric`, relative to
/// `.body`) and Ink colours become the semantic label colours.
public struct Icon: View {
    
    public static let sfSymbolToZuperSizeRatio: CGFloat = 0.75
    public static let averageIconContentPadding: CGFloat = .xxxSmall
    
    @Environment(\.sizeCategory) var sizeCategory
    @Environment(\.zuperVariant) private var variant
    @ScaledMetric(relativeTo: .body) private var nativeScale: CGFloat = 1

    /// Dynamic Type multiplier: Apple's curve in the native variant, Zuper's ratio table otherwise.
    private var scale: CGFloat { variant == .native ? nativeScale : sizeCategory.ratio }
    
    let content: Content
    let size: Size
    let baselineOffset: CGFloat
    
    public var body: some View {
        if content.isEmpty == false, variant == .native, case .sfSymbol = content {
            // An SF Symbol has a real text baseline: Apple aligns it to the text with no custom guide.
            nativeIconContent
        } else if content.isEmpty == false {
            iconContent
                .alignmentGuide(.firstTextBaseline) { dimensions in
                    iconContentBaselineOffset(height: dimensions.height)
                }
                .alignmentGuide(.lastTextBaseline) { dimensions in
                    iconContentBaselineOffset(height: dimensions.height)
                }
        }
    }
    
    @ViewBuilder var iconContent: some View {
        if variant == .native {
            nativeIconContent
        } else {
            zuperIconContent
        }
    }

    /// Native (IOS-4997 review 5/33), measured against `Image(systemName:)` on iOS 27.2: SF Symbols take the
    /// font of the size's text style, so they match the text beside them and follow that style's Dynamic
    /// Type curve, as Apple's do. Custom point sizes and images scale on the same per-style curve, width and
    /// height together.
    @ViewBuilder var nativeIconContent: some View {
        switch content {
        case .image(let image, let mode):
            let side = nativeScaled(size.value)
            image
                .resizable()
                .aspectRatio(contentMode: mode)
                .frame(width: side, height: side)
                .accessibility(hidden: true)
        case .sfSymbol(let systemName, let color?, let weight):
            Image(systemName: systemName)
                .foregroundColor(Self.nativeColor(color))
                .font(nativeSymbolFont(weight: weight))
        case .sfSymbol(let systemName, nil, let weight):
            Image(systemName: systemName)
                .font(nativeSymbolFont(weight: weight))
        case .none:
            EmptyView()
        }
    }

    /// The text style's font for semantic sizes; a point size scaled on the text style's curve otherwise.
    private func nativeSymbolFont(weight: Font.Weight) -> Font {
        switch size {
        case .fontSize, .custom:
            return .system(size: nativeScaled(size.value * Self.sfSymbolToZuperSizeRatio), weight: weight)
        default:
            return .system(size.textStyle, weight: weight)
        }
    }

    /// `value` scaled by Dynamic Type on the curve of the size's text style (`UIFontMetrics`).
    private func nativeScaled(_ value: CGFloat) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(sizeCategory))
        return UIFontMetrics(forTextStyle: size.textStyle.uiTextStyle).scaledValue(for: value, compatibleWith: traits)
    }

    @ViewBuilder var zuperIconContent: some View {
        switch content {
        case .image(let image, let mode):
            image
                .resizable()
                .aspectRatio(contentMode: mode)
                .frame(width: size.value, height: size.value * scale)
                .accessibility(hidden: true)
        case .sfSymbol(let systemName, let color?, let weight):
            Image(systemName: systemName)
                .foregroundColor(variant == .native ? Self.nativeColor(color) : color)
                .font(.system(size: size.value * Self.sfSymbolToZuperSizeRatio * scale, weight: weight))
        case .sfSymbol(let systemName, nil, let weight):
            Image(systemName: systemName)
            // foregroundColor(nil) prevents further overrides
                .font(.system(size: size.value * Self.sfSymbolToZuperSizeRatio * scale, weight: weight))
        case .none:
            EmptyView()
        }
    }
    
    /// Ink tokens as semantic label colours; any other colour is kept.
    static func nativeColor(_ color: Color) -> Color {
        switch color {
        case .inkDark:      return Color(uiColor: .label)
        case .inkNormal:    return Color(uiColor: .secondaryLabel)
        case .inkLight:     return Color(uiColor: .tertiaryLabel)
        case .blueNormal:   return Color(uiColor: .systemBlue)
        case .greenNormal:  return Color(uiColor: .systemGreen)
        case .orangeNormal: return Color(uiColor: .systemOrange)
        case .redNormal:    return Color(uiColor: .systemRed)
        default:            return color
        }
    }

    func iconContentBaselineOffset(height: CGFloat) -> CGFloat {
        baselineOffset + size.textBaselineAlignmentGuide(sizeCategory: sizeCategory, height: height)
    }
}

// MARK: - Inits
public extension Icon {
    
    /// Creates Zuper Icon component for provided icon content.
    ///
    /// - Parameters:
    ///     - content: Icon content. Can optionally include the color override.
    ///     - size: Icon size. Defaults to `.default` (20pt).
    ///     - baselineOffset: Manual baseline adjustment. Defaults to `0`.
    init(content: Icon.Content, size: Size = .default, baselineOffset: CGFloat = 0) {
        self.content = content
        self.size = size
        self.baselineOffset = baselineOffset
    }

    /// Creates Zuper Icon component for provided Image.
    ///
    /// - Parameters:
    ///   - image: The Image to display.
    ///   - size: Icon size. Defaults to `.default` (20pt).
    ///   - baselineOffset: Manual baseline adjustment. Defaults to `0`.
    init(image: Image, size: Size = .default, baselineOffset: CGFloat = 0) {
        self.init(
            content: .image(image),
            size: size,
            baselineOffset: baselineOffset
        )
    }

    /// Creates Zuper Icon component for provided SF Symbol with specified color and weight.
    ///
    /// - Parameters:
    ///   - sfSymbol: The SF Symbol name (e.g., "chevron.right", "checkmark.circle.fill").
    ///   - size: Icon size. Defaults to `.default` (20pt).
    ///   - color: SF Symbol color. Can be set to `nil` and specified later using `.foregroundColor()` modifier.
    ///   - weight: SF Symbol weight to match text weight per Apple HIG. Defaults to `.regular`.
    ///   - baselineOffset: Manual baseline adjustment. Defaults to `0`.
    init(
        sfSymbol: String,
        size: Size = .default,
        color: Color? = .inkDark,
        weight: Font.Weight = .regular,
        baselineOffset: CGFloat = 0
    ) {
        self.init(
            content: .sfSymbol(sfSymbol, color: color, weight: weight),
            size: size,
            baselineOffset: baselineOffset
        )
    }
}

// MARK: - Types
public extension Icon {
    
    /// Defines content of an Icon for use in other components.
    /// An optional color can be provided. If not provided, color can be specified later, using `.foregroundColor()` modifier.
    ///
    /// Icon size in Zuper components is determined by enclosing component.
    enum Content: Equatable {
        /// Icon using custom Image with overridable size.
        case image(Image, mode: ContentMode = .fit)
        /// SF Symbol with optional color and weight.
        /// Weight parameter allows matching icon weight with text weight per Apple HIG.
        case sfSymbol(String, color: Color? = nil, weight: Font.Weight = .regular)

        case none

        public var isEmpty: Bool {
            switch self {
            case .image:                            return false
            case .sfSymbol(let sfSymbol, _, _):     return sfSymbol.isEmpty
            case .none:
                return true
            }
        }

        /// The SF Symbol weight for this content.
        public var weight: Font.Weight {
            switch self {
            case .sfSymbol(_, _, let weight):       return weight
            default:                                return .regular
            }
        }
    }
    
    /// Icon sizes aligned with Apple Human Interface Guidelines.
    ///
    /// ## Apple HIG Recommendations
    /// Icons should match the size of accompanying text for visual harmony.
    /// Use `.text(TextSize)` for automatic alignment with text components.
    ///
    /// ## Semantic Sizes (Recommended)
    /// - `.default` (20pt) - Standard icon size for body text
    /// - `.compact` (16pt) - Smaller icons for captions/footnotes
    /// - `.comfortable` (24pt) - Larger icons for titles
    ///
    enum Size: Equatable {

        // MARK: - Apple HIG Semantic Sizes (Recommended)

        /// 16pt - Compact icon for captions, footnotes, small UI elements.
        case compact

        /// 20pt - Default icon size, pairs well with body/subheadline text.
        case `default`

        /// 24pt - Comfortable icon for callouts and secondary headings.
        case comfortable

        /// 28pt - Large icon for titles and prominent UI elements.
        case prominent

        // MARK: - Dynamic Sizes (Text-Aligned)

        /// Size based on Font size (multiplied by 1.31 for visual balance).
        case fontSize(CGFloat)
        /// Size automatically matched to `Text` size.
        case text(TextSize)
        /// Size automatically matched to `Heading` style.
        case heading(Heading.Style)
        /// Size automatically matched to `Label` title style.
        case label(Label.Style)
        /// Custom size in points.
        case custom(CGFloat)

        // MARK: - Legacy Sizes (Backward Compatibility)

        /// 16pt - Use `.compact` instead.
        @available(*, deprecated, renamed: "compact", message: "Use .compact for Apple HIG alignment")
        case small

        /// 20pt - Use `.default` instead.
        @available(*, deprecated, renamed: "default", message: "Use .default for Apple HIG alignment")
        case normal

        /// 24pt - Use `.comfortable` instead.
        @available(*, deprecated, renamed: "comfortable", message: "Use .comfortable for Apple HIG alignment")
        case large

        /// 28pt - Use `.prominent` instead.
        @available(*, deprecated, renamed: "prominent", message: "Use .prominent for Apple HIG alignment")
        case xLarge

        // MARK: - Computed Properties

        public var value: CGFloat {
            switch self {
            case .compact, .small:                  return 16
            case .default, .normal:                 return 20
            case .comfortable, .large:              return 24
            case .prominent, .xLarge:               return 28
            case .fontSize(let size):               return round(size * 1.31)
            case .text(let size):                   return size.iconSize
            case .heading(let style):               return style.iconSize
            case .label(let style):                 return style.iconSize
            case .custom(let size):                 return size
            }
        }

        public var textStyle: Font.TextStyle {
            switch self {
            case .compact, .small:                  return TextSize.caption.textStyle
            case .default, .normal:                 return TextSize.subheadline.textStyle
            case .comfortable, .large:              return TextSize.callout.textStyle
            case .prominent, .xLarge:               return TextSize.title3.textStyle
            case .fontSize:                         return .body
            case .text(let size):                   return size.textStyle
            case .heading(let style):               return style.textStyle
            case .label(let style):                 return style.textStyle
            case .custom:                           return .body
            }
        }

        public static func == (lhs: Icon.Size, rhs: Icon.Size) -> Bool {
            lhs.value == rhs.value
        }

        /// Default text line height for icon size.
        public var textLineHeight: CGFloat {
            switch self {
            case .compact, .small:                  return TextSize.caption.iconSize
            case .default, .normal:                 return TextSize.subheadline.iconSize
            case .comfortable, .large:              return TextSize.callout.iconSize
            case .prominent, .xLarge:               return TextSize.title3.iconSize
            case .fontSize(let size):               return round(size * 1.31)
            case .text(let size):                   return size.iconSize
            case .heading(let style):               return style.iconSize
            case .label(let style):                 return style.iconSize
            case .custom(let size):                 return size
            }
        }

        /// Text line height for icon size for specified ContentSizeCategory.
        public func dynamicTextLineHeight(sizeCategory: ContentSizeCategory) -> CGFloat {
            round(textLineHeight * sizeCategory.ratio)
        }

        public func textBaselineAlignmentGuide(sizeCategory: ContentSizeCategory, height: CGFloat) -> CGFloat {
            round(dynamicTextLineHeight(sizeCategory: sizeCategory) * Text.firstBaselineRatio + height / 2)
        }

        public func baselineOffset(sizeCategory: ContentSizeCategory) -> CGFloat {
            round(dynamicTextLineHeight(sizeCategory: sizeCategory) * 0.2)
        }
    }
    
    enum Placement {
        case leading
        case trailing
    }
}

// MARK: - TextRepresentable
extension Icon: TextRepresentable {
    
    public func swiftUIText(sizeCategory: ContentSizeCategory) -> SwiftUI.Text? {
        if content.isEmpty { return nil }
        return text(sizeCategory: sizeCategory)
    }
    
    func text(sizeCategory: ContentSizeCategory) -> SwiftUI.Text {
        switch content {
        case .image(let image, _):
            return SwiftUI.Text(image.resizable())
                .baselineOffset(baselineOffset)
        case .sfSymbol(let systemName, let color?, let weight):
            return SwiftUI.Text(Image(systemName: systemName)).foregroundColor(color)
                .baselineOffset(baselineOffset)
                .font(.system(size: size.value * Self.sfSymbolToZuperSizeRatio * sizeCategory.ratio, weight: weight))
        case .sfSymbol(let systemName, nil, let weight):
            return SwiftUI.Text(Image(systemName: systemName))
                .baselineOffset(baselineOffset)
                .font(.system(size: size.value * Self.sfSymbolToZuperSizeRatio * sizeCategory.ratio, weight: weight))
        case .none:
            return SwiftUI.Text("")
                .baselineOffset(baselineOffset)
                .font(.system(size: size.value * Self.sfSymbolToZuperSizeRatio * sizeCategory.ratio))
        }
    }
    
    var textBaselineOffset: CGFloat {
        baselineOffset - size.baselineOffset(sizeCategory: sizeCategory)
    }
}

// MARK: - Previews
struct IconPreviews: PreviewProvider {
    
    static let multilineText = "Multiline\nlong\ntext"
    static let sfSymbol = "info.circle.fill"
    
    static var previews: some View {
        PreviewWrapper {
            standalone
            snapshotSizes
            snapshotSizesText
            snapshotSizesLabelText
            snapshotSizesHeading
            snapshotSizesLabelHeading
            alignments
            baseline
            storybookMix
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var standalone: some View {
        Icon(content: .sfSymbol(sfSymbol, color: .inkDark))
    }
    
    static var storybook: some View {
        VStack(alignment: .leading, spacing: .medium) {
            snapshotSizes
            snapshotSizesText
            snapshotSizesHeading
            alignments
        }
    }
    
    static var snapshotSizes: some View {
        VStack(alignment: .leading, spacing: .small) {
            HStack(spacing: .xSmall) {
                Text("16", color: .custom(.redNormal))

                HStack(alignment: .firstTextBaseline, spacing: .xxSmall) {
                    Icon(content: .sfSymbol("person.fill", color: .inkDark), size: .small)
                    Text("Caption text and icon size", size: .caption)
                }
                .overlay(Separator(thickness: .hairline), alignment: .top)
                .overlay(Separator(thickness: .hairline), alignment: .bottom)
            }
            HStack(spacing: .xSmall) {
                Text("20", color: .custom(.orangeNormal))

                HStack(alignment: .firstTextBaseline, spacing: .xxSmall) {
                    Icon(content: .sfSymbol("person.fill", color: .inkDark), size: .normal)
                    Text("Subheadline text and icon size", size: .subheadline)
                }
                .overlay(Separator(thickness: .hairline), alignment: .top)
                .overlay(Separator(thickness: .hairline), alignment: .bottom)
            }
            HStack(spacing: .xSmall) {
                Text("24", color: .custom(.greenNormal))

                HStack(alignment: .firstTextBaseline, spacing: .xxSmall) {
                    Icon(content: .sfSymbol("person.fill", color: .inkDark), size: .large)
                    Text("Callout text and icon size", size: .callout)
                }
                .overlay(Separator(thickness: .hairline), alignment: .top)
                .overlay(Separator(thickness: .hairline), alignment: .bottom)
            }
        }
    }
    
    static func headingStack(_ style: Heading.Style) -> some View {
        HStack(spacing: .xSmall) {
            HStack(alignment: .firstTextBaseline, spacing: .xxSmall) {
                Icon(content: .sfSymbol("person.fill", color: .inkDark), size: .heading(style))
                Text("Heading", size: style.textSize, weight: style.weight)
            }
            .overlay(Separator(thickness: .hairline), alignment: .top)
            .overlay(Separator(thickness: .hairline), alignment: .bottom)
        }
    }
    
    static func labelHeadingStack(_ style: Heading.Style) -> some View {
        HStack(spacing: .xSmall) {
            Label("Label Heading", icon: .sfSymbol("person.fill", color: .inkDark), style: .heading(style))
                .overlay(Separator(thickness: .hairline), alignment: .top)
                .overlay(Separator(thickness: .hairline), alignment: .bottom)
        }
    }
    
    static func labelTextStack(_ size: TextSize) -> some View {
        HStack(spacing: .xSmall) {
            Label("Label Text", icon: .sfSymbol("person.fill", color: .inkDark), style: .text(size))
                .overlay(Separator(), alignment: .top)
                .overlay(Separator(), alignment: .bottom)
        }
    }
    
    static func textStack(_ size: TextSize) -> some View {
        HStack(spacing: .xSmall) {
            HStack(alignment: .firstTextBaseline, spacing: .xxSmall) {
                Icon(content: .sfSymbol("person.fill", color: .inkDark), size: .text(size))
                Text("Text", size: size)
            }
            .overlay(Separator(), alignment: .top)
            .overlay(Separator(), alignment: .bottom)
        }
    }
    
    static var snapshotSizesText: some View {
        VStack(alignment: .leading, spacing: .small) {
            textStack(.small)
            textStack(.normal)
            textStack(.large)
            textStack(.xLarge)
            textStack(.custom(50))
        }
        .previewDisplayName("Calculated sizes for Text")
    }
    
    static var snapshotSizesLabelText: some View {
        VStack(alignment: .leading, spacing: .small) {
            labelTextStack(.small)
            labelTextStack(.normal)
            labelTextStack(.large)
            labelTextStack(.xLarge)
            labelTextStack(.custom(50))
        }
        .previewDisplayName("Calculated sizes for Text in Label")
    }
    
    static var snapshotSizesHeading: some View {
        VStack(alignment: .leading, spacing: .small) {
            headingStack(.h6)
            headingStack(.h5)
            headingStack(.h4)
            headingStack(.h3)
            headingStack(.h2)
            headingStack(.h1)
            headingStack(.displaySubtitle)
            headingStack(.display)
        }
        .previewDisplayName("Calculated sizes for Heading")
    }
    
    static var snapshotSizesLabelHeading: some View {
        VStack(alignment: .leading, spacing: .small) {
            labelHeadingStack(.h6)
            labelHeadingStack(.h5)
            labelHeadingStack(.h4)
            labelHeadingStack(.h3)
            labelHeadingStack(.h2)
            labelHeadingStack(.h1)
            labelHeadingStack(.displaySubtitle)
            labelHeadingStack(.display)
        }
        .previewDisplayName("Calculated sizes for Heading in Label")
    }
    
    static var storybookMix: some View {
        VStack(alignment: .leading, spacing: .small) {
            Text("SF Symbol vs Zuper sizes (custom-font-label)", size: .caption)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Group {
                    Icon(sfSymbol: sfSymbol, size: .custom(TextSize.title3.iconSize), color: nil)
                    Icon(sfSymbol: sfSymbol, size: .fontSize(TextSize.title3.value), color: nil)
                    Icon(sfSymbol: sfSymbol, size: .label(.text(.title3)), color: nil)
                    Color.clear.frame(width: .xSmall, height: 1)
                    Icon(sfSymbol:sfSymbol, size: .custom(TextSize.title3.iconSize), color: nil)
                    Icon(sfSymbol:sfSymbol, size: .fontSize(TextSize.title3.value), color: nil)
                    Icon(sfSymbol:sfSymbol, size: .label(.text(.title3)), color: nil)
                    Color.clear.frame(width: .xSmall, height: 1)
                    Text("Title3", size: .title3, color: nil)
                }
                .foregroundColor(.blueNormal)
                .border(Color.cloudLightActive, width: .hairline)
            }
            .background(Separator(thickness: .hairline), alignment: .init(horizontal: .center, vertical: .firstTextBaseline))

            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Group {
                    Icon(sfSymbol: sfSymbol, size: .custom(TextSize.caption.iconSize), color: nil)
                    Icon(sfSymbol: sfSymbol, size: .fontSize(TextSize.caption.value), color: nil)
                    Icon(sfSymbol: sfSymbol, size: .label(.text(.caption)), color: nil)
                    Color.clear.frame(width: .xSmall, height: 1)
                    Icon(content: .sfSymbol("", color: .clear))
                    Icon(sfSymbol:sfSymbol, size: .custom(TextSize.title3.iconSize), color: nil)
                    Icon(sfSymbol:sfSymbol, size: .custom(TextSize.title3.iconSize), color: nil)
                    Icon(sfSymbol:sfSymbol, size: .custom(TextSize.title3.iconSize), color: nil)
                    Color.clear.frame(width: .xSmall, height: 1)
                    Text("Caption", size: .caption, color: nil)
                }
                .foregroundColor(.blueNormal)
                .border(Color.cloudLightActive, width: .hairline)
            }
            .background(Separator(thickness: .hairline), alignment: .init(horizontal: .center, vertical: .firstTextBaseline))
            
            Text("Flag - Image - SF Symbol sizes", size: .caption)
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Group {
                    Icon(image: Image(systemName: "circle.fill"))
                    Icon(sfSymbol: sfSymbol, size: .xLarge, color: nil)
                    Text("Text", size: .custom(20), color: nil)
                }
                .foregroundColor(.blueNormal)
                .border(Color.cloudLightActive, width: .hairline)
            }
            .background(Separator(thickness: .hairline), alignment: .init(horizontal: .center, vertical: .firstTextBaseline))

            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Group {
                    Icon(image: Image(systemName: "circle.fill"))
                    Icon(sfSymbol: sfSymbol, size: .small, color: nil)
                    Text("Text", size: .caption, color: nil)
                }
                .foregroundColor(.blueNormal)
                .border(Color.cloudLightActive, width: .hairline)
            }
            .background(Separator(thickness: .hairline), alignment: .init(horizontal: .center, vertical: .firstTextBaseline))

            Text("Baseline alignment", size: .caption)
            HStack(alignment: .firstTextBaseline) {
                Group {
                    Text("O", size: .custom(30))
                    Icon(content:.sfSymbol(sfSymbol, color: .inkDark), size: .fontSize(30))
                    Icon(content:.sfSymbol(sfSymbol, color: .inkDark), size: .fontSize(8))
                    Text("O", size: .custom(8))
                    Text("Text", size: .subheadline)
                }
                .border(Color.cloudLightActive, width: .hairline)
            }
            .background(Separator(thickness: .hairline), alignment: .init(horizontal: .center, vertical: .firstTextBaseline))

            Text("Icon color override", size: .caption)
            HStack(alignment: .firstTextBaseline) {
                Icon(content: .sfSymbol("grid.circle.fill", color: .inkDark), size: .xLarge)
                Icon(content: .sfSymbol("grid.circle.fill", color: .inkDark))
                Icon(content: .sfSymbol("grid.circle.fill", color: .inkDark), size: .text(.caption))
                Text("Text", size: .caption, color: nil)
            }
            .foregroundColor(.blueDark)
            .background(Separator(thickness: .hairline), alignment: .init(horizontal: .center, vertical: .firstTextBaseline))
        }
    }
    
    static var alignments: some View {
        VStack(spacing: .medium) {
            HStack(spacing: .medium) {
                HStack(alignment: .firstTextBaseline, spacing: .xSmall) {
                    Icon(content: .sfSymbol("grid.circle.fill", color: .inkDark))
                    Text(multilineText)
                }
                HStack(alignment: .lastTextBaseline, spacing: .xSmall) {
                    Icon(content: .sfSymbol("grid.circle.fill", color: .inkDark))
                    Text(multilineText)
                }
            }
            Label("Multiline\nlong\nLabel", icon: .sfSymbol("grid.circle.fill", color: .inkDark), style: .text())
        }
    }
    
    static var baseline: some View {
        VStack(alignment: .leading, spacing: .large) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("Standalone")
                
                Group {
                    Icon(sfSymbol: sfSymbol, size: .small, baselineOffset: 0)
                    Icon(sfSymbol: sfSymbol, size: .small, baselineOffset: .xxxSmall)
                    Icon(sfSymbol: sfSymbol, size: .small, baselineOffset: -.xxxSmall)
                    
                    Icon(content:.sfSymbol("airplane", color: .inkDark), size: .small, baselineOffset: 0)
                    Icon(content:.sfSymbol("airplane", color: .inkDark), size: .small, baselineOffset: .xxxSmall)
                    Icon(content:.sfSymbol("airplane", color: .inkDark), size: .small, baselineOffset: -.xxxSmall)
                }
                .border(Color.cloudLightActive, width: .hairline)
            }
            
            ZText("Concatenated")
            + Icon(sfSymbol: sfSymbol, size: .small, baselineOffset: 0)
            + Icon(sfSymbol: sfSymbol, size: .small, baselineOffset: .xxxSmall)
            + Icon(sfSymbol: sfSymbol, size: .small, baselineOffset: -.xxxSmall)
            + Icon(content:.sfSymbol("airplane", color: .inkDark), size: .small, baselineOffset: 0)
            + Icon(content:.sfSymbol("airplane", color: .inkDark), size: .small, baselineOffset: .xxxSmall)
            + Icon(content:.sfSymbol("airplane", color: .inkDark), size: .small, baselineOffset: -.xxxSmall)
        }
    }
    
    static var snapshot: some View {
        VStack(spacing: .medium) {
            IconPreviews.snapshotSizes
            Separator()
            IconPreviews.storybookMix
        }
        .padding(.medium)
    }
}

struct IconDynamicTypePreviews: PreviewProvider {
    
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
        IconPreviews.snapshotSizes
        IconPreviews.storybookMix
    }
}

struct IconUsagePreview: PreviewProvider{
    
    static var previews: some View{
        HStack{
            Icon(image: Image(systemName: "circle.fill"))
            Icon(image: Image("TicketFlexi", bundle: .current))
        }
    }
}

private extension Font.TextStyle {
    var uiTextStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle:   return .largeTitle
        case .title:        return .title1
        case .title2:       return .title2
        case .title3:       return .title3
        case .headline:     return .headline
        case .subheadline:  return .subheadline
        case .callout:      return .callout
        case .footnote:     return .footnote
        case .caption:      return .caption1
        case .caption2:     return .caption2
        default:            return .body
        }
    }
}
