import SwiftUI

/// Displays a single, less important action a user can take.
///
/// Native variant: a SwiftUI `Button` with the `.borderless` style (iOS text button): `.body` text in the
/// app tint, system press feedback, `role: .destructive` for destructive, system status colours.
public struct ButtonLink: View {

    @Environment(\.zuperVariant) private var variant

    let label: String
    let colorStyle: ColorStyle
    let iconContent: Icon.Content
    let style: TypeStyle
    let size: Size
    let action: () -> Void

    public var body: some View {
        if variant == .native {
            nativeBody
        } else {
            zuperBody
        }
    }

    private var nativeBody: some View {
        // 4.1.1 (IOS-5212): a 44 pt tap area at every size, 44 × 44 for an icon-only link (HIG). A `.default` link reports
        // its text's own size to its parent, so the extra area takes no layout room: one-line links sit where they did.
        NativeTapAreaLayout(isOn: size == .default, includesWidth: style == .icon) {
            SwiftUI.Button(role: colorStyle == .destructive ? .destructive : nil, action: action) {
                HStack(spacing: .xSmall) {
                    // SF Symbols take the text's font, as in Apple's buttons (review 21/33).
                    if style != .text, case .sfSymbol(let name, _, let weight) = iconContent {
                        if style == .icon {
                            Image(systemName: name).fontWeight(weight)
                        } else {
                            SwiftUI.Label { SwiftUI.Text(label) } icon: { Image(systemName: name).fontWeight(weight) }
                        }
                    } else {
                        if style != .text {
                            Icon(content: iconContent, size: iconSize)
                        }
                        if style != .icon {
                            SwiftUI.Text(label)
                        }
                    }
                }
                .font(.body)
                // Fills what `NativeTapAreaLayout` proposes (44 pt), and is only as tall as its text when asked for its own size.
                .frame(maxWidth: size == .default && style == .icon ? .infinity : size.maxWidth,
                       minHeight: size == .default ? nil : 44,
                       maxHeight: size == .default ? .infinity : nil)
                .contentShape(Rectangle())
                // Destructive text in the readable red (5.7:1 light, 6.7:1 dark); system red text is 3.2:1 on the grouped
                // background (decision A1). A destructive action next to the main button is this text button, not a
                // second filled button (decision N12).
                .foregroundStyle(colorStyle == .destructive
                    ? AnyShapeStyle(Color(uiColor: Status.critical.nativeTintedTextColor)) : AnyShapeStyle(.tint))
            }
            .buttonStyle(.borderless)
            .tint(colorStyle.nativeTint)
        }
    }

    private var zuperBody: some View {
        SwiftUI.Button(
            action: {
                HapticsProvider.sendHapticFeedback(.light(0.5))
                action()
            },
            label: {
                HStack(spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: .xSmall) {
                        if style != .text {
                            Icon(content: iconContent, size: iconSize)
                        }
                        if style != .icon {
                            Text(
                                label,
                                size: .subheadline,
                                color: TextColor.custom(colorStyle.color.normal),
                                weight: .semibold)
                            .padding(.vertical, verticalPadding)
                        }
                    }

                    TextStrut(.subheadline)
                        .padding(.vertical, verticalPadding)
                }
            }
        )
        .buttonStyle(ZuperStyle(style: colorStyle, size: size, typeStyle: style))
    }
    
    var iconSize: Icon.Size {
        switch size {
            case .default:          return .default
            case .button:           return .comfortable
            case .buttonSmall:      return .compact
        }
    }

    var verticalPadding: CGFloat {
        switch size {
            case .default:              return 0
            case .button:               return Button.Size.default.verticalPadding
            case .buttonSmall:          return .xSmall - 1
        }
    }
}

// MARK: - Inits
public extension ButtonLink {

    /// Creates Zuper ButtonLink component.
    init(
        _ label: String = "",
        style :TypeStyle = .default,
        colorStyle: ColorStyle = .primary,
        icon: Icon.Content = .none,
        size: Size = .default,
        action: @escaping () -> Void = {}
    ) {
        self.label = label
        self.style = style
        self.colorStyle = colorStyle
        self.iconContent = icon
        self.size = size
        self.action = action
    }
}

// MARK: - Types
public extension ButtonLink {

    enum ColorStyle: Equatable {
        case primary
        case neutral
        case destructive
        case status(_ status: Status)
        case custom(colors: (normal: UIColor, active: UIColor))

        public var color: (normal: UIColor, active: UIColor) {
            switch self {
                case .primary:              return (.productNormal, .productLightActive)
                case .neutral:            return (.inkDark, .cloudDark)
                case .destructive:             return (.redNormal, .redLightActive)
                case .status(.info):        return (.blueNormal, .blueLightActive)
                case .status(.success):     return (.greenNormal, .greenLightActive)
                case .status(.warning):     return (.orangeNormal, .orangeLightActive)
                case .status(.critical):    return (.redNormal, .redLightActive)
                case .custom(let colors):   return colors
            }
        }

        /// Native tint (review 21/33, decision B1: tappable text is blue). Primary is system blue, set explicitly
        /// (`.tint(nil)` only happened to reset to blue); destructive is red via `role: .destructive`; Zuper colour
        /// tokens passed as `.custom` become their system colours so they adapt like Apple's; other colours are kept.
        var nativeTint: SwiftUI.Color? {
            switch self {
                case .primary:                  return Color(uiColor: .systemBlue)
                case .destructive:              return nil
                case .neutral:                  return .primary
                case .status(let status):       return Color(uiColor: status.nativeUIColor)
                case .custom(let colors):       return Color(uiColor: Self.nativeColor(for: colors.normal))
            }
        }

        /// Zuper tokens as system colours; any other colour unchanged.
        static func nativeColor(for color: UIColor) -> UIColor {
            switch color {
                case .blueNormal, .blueDark:    return .systemBlue
                case .inkDark:                  return .label
                case .inkNormal:                return .secondaryLabel
                case .redNormal:                return .systemRed
                default:                        return color
            }
        }

        public static func ==(lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
                case
                    (.primary, .primary),
                    (.neutral, .neutral),
                    (.destructive, .destructive),
                    (.custom, .custom):
                    return true
                case (.status(let lstatus), .status(let rstatus)) where lstatus == rstatus:
                    return true
                default:
                    return false
            }
        }
    }

    enum Size {
        case `default`
        case button
        case buttonSmall
        
        public var maxWidth: CGFloat? {
            switch self {
                case .default:                  return nil
                case .button, .buttonSmall:     return .infinity
            }
        }
    }
    
    struct ZuperStyle: ButtonStyle {

        let style: ColorStyle
        let size: ButtonLink.Size
        let typeStyle: TypeStyle

        public func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .foregroundColor(Color(configuration.isPressed ? style.color.active : style.color.normal))
                .frame(
                    minWidth: typeStyle == .icon ? .comfortable : nil,
                    maxWidth: size.maxWidth,
                    minHeight: typeStyle == .icon ? .comfortable : nil
                )
                .contentShape(Rectangle())
        }
    }
    
    enum TypeStyle: Equatable {
        case `default` // Both Text and Image. here Image is optional
        case text // only Text
        case icon // only Image
    }
}

// MARK: - Previews
struct ButtonLinkPreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            zuper
            standalone
            styles
                .previewDisplayName("Styles")
            sizing
            storybook
            storybookStatus
                .previewDisplayName("Status")
            storybookSizes
                .previewDisplayName("Sizes")

            snapshotsCustom
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var zuper: some View {
        VStack(alignment:.center, spacing:20) {
            ButtonLink("Text Button", style: .text, colorStyle: .primary)
            HStack {
                Spacer()
                ButtonLink("", style: .icon, colorStyle: .primary, icon: gridIcon)
                Spacer()
            }
        }.previewDisplayName("Zuper Buttons")
    }

    static var standalone: some View {
        VStack(spacing: 0) {
            ButtonLink("ButtonLink")
            ButtonLink("") // EmptyView
            ButtonLink()   // EmptyView
        }
    }
    
    static var styles: some View {
        HStack(spacing: .xxLarge) {
            VStack(alignment: .leading, spacing: .large) {
                ButtonLink("ButtonLink Primary", style: .default, colorStyle: .primary)
                ButtonLink("ButtonLink Secondary",style: .text, colorStyle: .neutral)
                ButtonLink(style: .icon, colorStyle: .destructive, icon: .alertCircle)
            }
            VStack(alignment: .leading, spacing: .large) {
                ButtonLink("ButtonLink Primary", colorStyle: .primary, icon: .person)
                ButtonLink("ButtonLink Secondary",style: .text, colorStyle: .neutral, icon: .infoCircle)
                ButtonLink("ButtonLink Critical",style: .icon, colorStyle: .destructive, icon: .alertCircle)
            }
        }
    }

    static var sizing: some View {
        VStack(alignment: .leading, spacing: .xSmall) {
            Group {
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ButtonLink("ButtonLink height \(state.wrappedValue)")
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ButtonLink("ButtonLink height \(state.wrappedValue)", icon: gridIcon)
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ButtonLink("ButtonLink button height \(state.wrappedValue)", size: .button)
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ButtonLink("ButtonLink button height \(state.wrappedValue)", icon: gridIcon, size: .button)
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ButtonLink("ButtonLink small height \(state.wrappedValue)", size: .buttonSmall)
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ButtonLink("ButtonLink small height \(state.wrappedValue)", icon: gridIcon, size: .buttonSmall)
                    }
                }
            }
            .border(Color.cloudNormal)
        }
    }

    static var storybook: some View {
        HStack(spacing: .xxLarge) {
            VStack(alignment: .leading, spacing: .large) {
                ButtonLink("ButtonLink Primary", colorStyle: .primary)
                ButtonLink("ButtonLink Secondary", colorStyle: .neutral)
                ButtonLink("ButtonLink Critical", colorStyle: .destructive)
            }
            VStack(alignment: .leading, spacing: .large) {
                ButtonLink("ButtonLink Primary", colorStyle: .primary, icon: .person)
                ButtonLink("ButtonLink Secondary", colorStyle: .neutral, icon: .infoCircle)
                ButtonLink("ButtonLink Critical", colorStyle: .destructive, icon: .alertCircle)
            }
        }
    }
    
    static var storybookStatus: some View {
        VStack(alignment: .leading, spacing: .large) {
            ButtonLink("ButtonLink Info", colorStyle: .status(.info), icon: .alertCircle)
            ButtonLink("ButtonLink Success", colorStyle: .status(.success), icon: .checkCircle)
            ButtonLink("ButtonLink Warning", colorStyle: .status(.warning), icon: .alert)
            ButtonLink("ButtonLink Critical", colorStyle: .status(.critical), icon: .alertCircle)
        }
    }
    
    static var storybookSizes: some View {
        VStack(alignment: .leading, spacing: .small) {
            ButtonLink("ButtonLink intrinsic size", icon: .infoCircle)
                .border(Color.cloudNormal)
            ButtonLink("ButtonLink small button size", icon: .infoCircle, size: .buttonSmall)
                .border(Color.cloudNormal)
            ButtonLink("ButtonLink button size", icon: .infoCircle, size: .button)
                .border(Color.cloudNormal)
        }
    }

    @ViewBuilder static var snapshotsCustom: some View {
        ButtonLink(
            "Custom <u>formatted</u> <ref>ref</ref> <applink1>https://localhost</applink1>",
            colorStyle: .custom(colors: (normal: .blueDark, active: .blueNormal)),
            icon: .infoCircle
        )
        .previewDisplayName("Custom")

        ButtonLink(style: .icon, icon: .infoCircle)
            .background(Color.blueLight)
            .padding(.vertical)
            .previewDisplayName("Icon only")
    }

    static var snapshot: some View {
        storybook
            .padding(.medium)
    }
}

struct ButtonLinkDynamicTypePreviews: PreviewProvider {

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
        ButtonLinkPreviews.standalone
        ButtonLinkPreviews.storybookSizes
    }
}

/// 4.1.1 (IOS-5212): gives a native `.default` `ButtonLink` a 44 pt tap area without taking layout room. It reports the
/// link's own (text) size to its parent and places the button at least 44 pt tall (and 44 pt wide for an icon-only link),
/// centred on that size, so the extra area overhangs evenly. A link taller than 44 pt (wrapping text) keeps its height.
struct NativeTapAreaLayout: SwiftUI.Layout {
    static let side: CGFloat = 44
    var isOn: Bool
    var includesWidth: Bool

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let link = subviews.first else { return .zero }
        guard isOn else { return link.sizeThatFits(proposal) }
        // The link's own size: its width as proposed (an icon-only link: its ideal width), its height as its text needs.
        return link.sizeThatFits(ProposedViewSize(width: includesWidth ? nil : proposal.width, height: nil))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let link = subviews.first else { return }
        guard isOn else {
            link.place(at: bounds.origin, proposal: proposal)
            return
        }
        let width = includesWidth ? max(Self.side, bounds.width) : bounds.width
        let height = max(Self.side, bounds.height)
        link.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center,
                   proposal: ProposedViewSize(width: width, height: height))
    }
}
