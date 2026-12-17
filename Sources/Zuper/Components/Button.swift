import SwiftUI

/// Displays a single important action a user can take.
///
/// Native variant: the system content-layer button styles, `.borderedProminent` for primary, prominent,
/// destructive (`role: .destructive`) and status, `.bordered` for secondary, neutral and subtle status;
/// capsule shape, system control sizes, no forced haptics. Not Liquid Glass: the HIG (Materials, Sep 2025)
/// says "Don't use Liquid Glass in the content layer", and Apple's own content buttons (Contacts "Add
/// Photo", iOS 26 / 27) are bordered. System toolbars and sheets apply glass to their own controls.
///
/// - Important: Component expands horizontally unless prevented by `fixedSize` or `idealSize` modifier.
public struct Button: View {

    @Environment(\.idealSize) var idealSize
    @Environment(\.zuperVariant) private var variant

    let label: String
    let iconContent: Icon.Content
    let disclosureIconContent: Icon.Content
    let style: Style
    let size: Size
    let action: () -> Void

    public var body: some View {
        if variant == .native {
            nativeStyled(nativeButton, prominent: style.isNativeProminent)
                // Audit (iOS 26 / 27): system buttons use the system label font; full-width buttons are
                // `.large`, buttons that hug their label (`.idealSize()`, e.g. in an empty state) `.regular`.
                .controlSize(size == .small ? .small : idealSize.horizontal == true ? .regular : .large)
                .buttonBorderShape(.capsule)
                .tint(style.nativeTint)
        } else {
            zuperBody
        }
    }

    private var nativeButton: some View {
        SwiftUI.Button(role: style.isNativeDestructive ? .destructive : nil, action: action) {
            HStack(spacing: .xSmall) {
                // SF Symbols take the button's font, as in Apple's buttons (a Label inside the button style);
                // measured against SwiftUI.Button on iOS 27.2 / 26.5 / 17.5 (review 20/33).
                if case .sfSymbol(let name, _, let weight) = iconContent {
                    if label.isEmpty {
                        Image(systemName: name).fontWeight(weight)
                    } else {
                        SwiftUI.Label { SwiftUI.Text(label) } icon: { Image(systemName: name).fontWeight(weight) }
                    }
                } else {
                    Icon(content: iconContent, size: iconSize)
                    if label.isEmpty == false {
                        SwiftUI.Text(label)
                    }
                }
                Icon(content: disclosureIconContent, size: iconSize)
            }
            .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity)
            // Brand-filled buttons: Product Normal is white in dark mode, where the system style keeps white text,
            // so the label takes the opposite colour (white on black, black on white).
            .modifier(BrandFilledLabel(isOn: style.isNativeBrandFilled))
            .modifier(SubtleStatusLabel(color: style.nativeSubtleTextColor))
        }
    }

    @ViewBuilder
    private func nativeStyled(_ button: some View, prominent: Bool) -> some View {
        if prominent { button.buttonStyle(.borderedProminent) } else { button.buttonStyle(.bordered) }
    }

    private var zuperBody: some View {
        SwiftUI.Button(
            action: {
                presentHapticFeedback()
                action()
            },
            label: {
                HStack(spacing: 0) {
                    if disclosureIconContent.isEmpty, idealSize.horizontal == nil {
                        Spacer(minLength: 0)
                    }

                    HStack(alignment: .firstTextBaseline, spacing: .xSmall) {
                        Icon(content: iconContent, size: iconSize)
                            .foregroundColor(style.foregroundColor)
                        text
                            .padding(.vertical, size.verticalPadding)
                    }

                    if idealSize.horizontal == nil {
                        Spacer(minLength: 0)
                    }

                    TextStrut(size.textSize)
                        .padding(.vertical, size.verticalPadding)

                    Icon(content: disclosureIconContent, size: iconSize)
                        .foregroundColor(style.foregroundColor)
                }
                .padding(.leading, leadingPadding)
                .padding(.trailing, trailingPadding)
            }
        )
        .buttonStyle(ButtonStyle(style: style, size: size))
        .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity)
    }

    var text: some View {
        Text(
            label,
            size: size.textSize,
            color: .custom(style.foregroundUIColor),
            weight: .semibold
        )
    }

    var isIconOnly: Bool {
        iconContent.isEmpty == false && label.isEmpty
    }
    
    var iconSize: Icon.Size {
        size == .small ? .small : .normal
    }

    var leadingPadding: CGFloat {
        label.isEmpty == false && iconContent.isEmpty ? size.horizontalPadding : size.horizontalIconPadding
    }

    var trailingPadding: CGFloat {
        label.isEmpty == false && disclosureIconContent.isEmpty ? size.horizontalPadding : size.horizontalIconPadding
    }

    func presentHapticFeedback() {
        switch style {
            case .primary, .prominent:
                HapticsProvider.sendHapticFeedback(.light(1))
            case .secondary, .neutral, .status(.info, _):
                HapticsProvider.sendHapticFeedback(.light(0.5))
            case .destructive, .status(.critical, _):
                HapticsProvider.sendHapticFeedback(.notification(.error))
            case .status(.warning, _):
                HapticsProvider.sendHapticFeedback(.notification(.warning))
            case .status(.success, _):
                HapticsProvider.sendHapticFeedback(.light(0.5))
        }
    }
}

// MARK: - Inits
public extension Button {

    /// Creates Zuper Button component.
    init(
        _ label: String,
        icon: Icon.Content = .none,
        style: Style = .primary,
        size: Size = .default,
        action: @escaping () -> Void = {}
    ) {
        self.label = label
        self.iconContent = icon
        self.disclosureIconContent = .none
        self.style = style
        self.size = size
        self.action = action
    }

    /// Creates Zuper Button component with icon only.
    init(
        _ icon: Icon.Content = .none,
        style: Style = .primary,
        size: Size = .default,
        action: @escaping () -> Void = {}
    ) {
        self.init(
            "",
            icon: icon,
            style: style,
            size: size,
            action: action
        )
    }
}

// MARK: - Types
extension Button {

    public enum Style {
        case primary
        case secondary
        case neutral
        case destructive
        case prominent
        case status(_ status: Status, subtle: Bool = false)

        /// Native: filled (`.glassProminent` / `.borderedProminent`) or not (`.glass` / `.bordered`).
        var isNativeProminent: Bool {
            switch self {
            case .primary, .prominent, .destructive, .status(_, false):    return true
            case .secondary, .neutral, .status(_, true):                    return false
            }
        }

        /// Filled with the brand colour (primary, prominent) in the native variant.
        var isNativeBrandFilled: Bool {
            switch self {
            case .primary, .prominent:  return true
            default:                    return false
            }
        }

        var isNativeDestructive: Bool {
            if case .destructive = self { return true }
            return false
        }

        /// Native tint. Primary, prominent and secondary use Zuper's brand colour (Product Normal: black, white in dark
        /// mode), the same colour as the `.zuper` primary button, so screens hosted outside the app's tinted root
        /// don't fall back to Apple blue (`.tint(nil)` resets to blue, review 20/33). Filled status and destructive
        /// buttons use the deeper status fill, so white text reads at 4.5:1 or more in light and dark (decision A1);
        /// Apple's bright system colours gave 2.0–3.6:1. Subtle ones keep the system colour for their tint and draw the
        /// label in `nativeSubtleTextColor`.
        var nativeTint: SwiftUI.Color? {
            switch self {
            case .primary, .prominent, .secondary:  return .productNormal
            case .neutral:                          return .primary
            case .destructive:                      return Color(uiColor: Status.critical.nativeSolidFillColor)
            case .status(let status, false):        return Color(uiColor: status.nativeSolidFillColor)
            case .status(let status, true):         return Color(uiColor: status.nativeUIColor)
            }
        }

        /// Subtle status buttons keep Apple's tinted background (the bright status colour) but draw the label in the
        /// readable status text colour, 4.5:1 or more on that tint (decision A1).
        var nativeSubtleTextColor: UIColor? {
            guard case .status(let status, true) = self else { return nil }
            // The badge text colour, a step stronger: the button's tint is a little denser than a badge's.
            return UIColor { traits in
                let base = status.nativeTintedTextColor.resolvedColor(with: traits)
                return traits.userInterfaceStyle == .dark ? base.mixed(with: .white, by: 0.25) : base.mixed(with: .black, by: 0.15)
            }
        }

        public var foregroundColor: Color {
            Color(foregroundUIColor)
        }

        public var foregroundUIColor: UIColor {
            switch self {
                case .primary:                  return .whiteNormal
                case .secondary:            return .productDark
                case .neutral:                return .inkDark
                case .destructive:                 return .white
                case .prominent:                return .whiteNormal
                case .status(.critical, false): return .white
                case .status(.critical, true):  return .redDarkHover
                case .status(.info, false):     return .white
                case .status(.info, true):      return .blueDarkHover
                case .status(.success, false):  return .white
                case .status(.success, true):   return .greenDarkHover
                case .status(.warning, false):  return .white
                case .status(.warning, true):   return .orangeDarkHover
            }
        }

        @ViewBuilder public var background: some View {
            switch self {
                case .primary:                  Color.productNormal
                case .secondary:            Color.productLight
                case .neutral:                Color.cloudNormal
                case .destructive:                 Color(uiColor: Status.critical.nativeSolidFillColor)
                case .prominent:                Color.inkDark
                case .status(.critical, false): Color(uiColor: Status.critical.nativeSolidFillColor)
                case .status(.critical, true):  Color.redLightHover
                case .status(.info, false):     Color(uiColor: Status.info.nativeSolidFillColor)
                case .status(.info, true):      Color.blueLightHover
                case .status(.success, false):  Color(uiColor: Status.success.nativeSolidFillColor)
                case .status(.success, true):   Color.greenLightHover
                case .status(.warning, false):  Color(uiColor: Status.warning.nativeSolidFillColor)
                case .status(.warning, true):   Color.orangeLightHover
            }
        }
        
        @ViewBuilder public var backgroundActive: some View {
            switch self {
                case .primary:                  Color.productNormalActive
                case .secondary:            Color.productLightActive
                case .neutral:                Color.cloudNormalActive
                case .destructive:                 Color(uiColor: Status.critical.nativeSolidFillPressedColor)
                case .prominent:                Color.inkDarkActive
                case .status(.critical, false): Color(uiColor: Status.critical.nativeSolidFillPressedColor)
                case .status(.critical, true):  Color.redLightActive
                case .status(.info, false):     Color(uiColor: Status.info.nativeSolidFillPressedColor)
                case .status(.info, true):      Color.blueLightActive
                case .status(.success, false):  Color(uiColor: Status.success.nativeSolidFillPressedColor)
                case .status(.success, true):   Color.greenLightActive
                case .status(.warning, false):  Color(uiColor: Status.warning.nativeSolidFillPressedColor)
                case .status(.warning, true):   Color.orangeLightActive
            }
        }
    }
    
    public enum Size {

        case `default`
        case small

        public var textSize: TextSize {
            switch self {
                case .default:      return .body        // 17pt - Apple HIG primary content
                case .small:        return .subheadline // 15pt - Apple HIG for compact buttons
            }
        }
        
        public var horizontalPadding: CGFloat {
            switch self {
                case .default:      return .medium
                case .small:        return .small
            }
        }

        public var horizontalIconPadding: CGFloat {
            switch self {
                case .default:      return .small
                case .small:        return verticalPadding
            }
        }

        public var verticalPadding: CGFloat {
            switch self {
                case .default:      return .small + 1          // Results in ±44 height at normal text size
                case .small:        return .xSmall + 1/3       // Results in ±32 height at normal text size
            }
        }
    }

    /// The default (`.zuper`) button surface: the style's background, darker while pressed, and the capsule corners.
    /// Public so app code can give a `Menu` the Zuper button look (IOS-5197):
    ///
    ///     Menu { … } label: {
    ///         Text(title, size: Button.Size.default.textSize, color: .custom(Button.Style.primary.foregroundUIColor), weight: .semibold)
    ///             .padding(.horizontal, .medium)
    ///             .padding(.vertical, Button.Size.default.verticalPadding)
    ///     }
    ///     .menuStyle(.button)
    ///     .buttonStyle(Zuper.Button.ButtonStyle(style: .primary))
    ///
    /// It draws the surface only; the label sets its own text and padding. In a `.zuperVariant(.native)` screen use
    /// SwiftUI's `.borderedProminent` instead, as the native `Zuper.Button` does.
    public struct ButtonStyle: SwiftUI.ButtonStyle {

        var style: Style
        var size: Size

        public init(style: Style = .primary, size: Size = .default) {
            self.style = style
            self.size = size
        }

        public func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .contentShape(Rectangle())
                .background(background(for: configuration))
                .cornerRadius(BorderRadius.iOS26)
        }
        
        @ViewBuilder func background(for configuration: Configuration) -> some View {
            if configuration.isPressed {
                style.backgroundActive
            } else {
                style.background
            }
        }
    }

    public struct Content: ExpressibleByStringLiteral {
        public let label: String
        public let action: () -> Void

        public init(_ label: String, action: @escaping () -> Void = {}) {
            self.label = label
            self.action = action
        }

        public init(stringLiteral value: String) {
            self.init(value)
        }
    }
}

let gridIcon: Icon.Content = .sfSymbol("square.grid.2x2", color: nil)

// MARK: - Previews
struct ButtonPreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            zuper
            standalone
            standaloneCombinations
            sizing

            storybook
            storybookStatus
            storybookMix
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var zuper: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Text("Zuper Buttons", size: .title, weight: .bold)
            Button("Primary Button", style: .primary)
            Button("Secondary Button", style: .secondary)
            Button("Neutral Button", style: .neutral)
            Button("Destructive Button", style: .destructive)
            Button("Prominent Button", style: .prominent)

            Text("Status Buttons", size: .title, weight: .bold)
            Button("Status Info", style: .status(.info))
            Button("Status Success", style: .status(.success))
            Button("Status Warning", style: .status(.warning))
            Button("Status Error", style: .status(.critical))
        }.previewDisplayName("Zuper Buttons")
    }
    

    static var standalone: some View {
        Button("Button", icon: gridIcon)
    }

    static var standaloneCombinations: some View {
        VStack(spacing: .medium) {
            Button("Button", icon: gridIcon)
            Button("Button")
            Button(gridIcon)
            Button(gridIcon)
                .idealSize()
            Button(.sfSymbol("arrow.up", color: .inkDark))
                .idealSize()
        }
    }

    static var sizing: some View {
        VStack(spacing: .medium) {
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Button("Button height \(state.wrappedValue)")
                }
            }
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Button("Button height \(state.wrappedValue)", icon: gridIcon)
                }
            }
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Button("Button small height \(state.wrappedValue)", size: .small)
                }
            }
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Button("Button small height \(state.wrappedValue)", icon: gridIcon, size: .small)
                        .idealSize()
                }
            }
        }
        .previewDisplayName("Sizing")
    }

    @ViewBuilder static var storybook: some View {
        LazyVStack(alignment: .leading, spacing: .xLarge) {
            buttons(.primary)
            buttons(.secondary)
            buttons(.neutral)
            buttons(.destructive)
        }
    }

    @ViewBuilder static var storybookStatus: some View {
        LazyVStack(alignment: .leading, spacing: .xLarge) {
            statusButtonStack(.info)
            statusButtonStack(.success)
            statusButtonStack(.warning)
            statusButtonStack(.critical)
        }.preferredColorScheme(.dark)
    }

    @ViewBuilder static var storybookMix: some View {
        VStack(alignment: .leading, spacing: .xLarge) {
            Button("Button with SF Symbol", icon: .sfSymbol("info.circle.fill"))
        }
    }

    /// A `Menu` given the Zuper button look with the public `ButtonStyle` (IOS-5197), next to a `Zuper.Button`.
    static var menuSnapshot: some View {
        VStack(spacing: .medium) {
            Button("Show related media", style: .primary) {}
                .idealSize()
            Menu {
                SwiftUI.Button("Customer") {}
                SwiftUI.Button("Project") {}
            } label: {
                Text("Show related media", size: Button.Size.default.textSize,
                     color: .custom(Button.Style.primary.foregroundUIColor), weight: .semibold)
                    .padding(.horizontal, .medium)
                    .padding(.vertical, Button.Size.default.verticalPadding)
            }
            .menuStyle(.button)
            .buttonStyle(Zuper.Button.ButtonStyle(style: .primary))
        }
        .padding(.medium)
    }

    static var snapshot: some View {
        VStack(alignment: .leading, spacing: .xLarge) {
            buttons(.primary)
            buttons(.secondary)
            buttons(.neutral)
            buttons(.destructive)
        }
        .padding(.medium)
    }

    @ViewBuilder static func buttons(_ style: Button.Style) -> some View {
        VStack(spacing: .small) {
            HStack(spacing: .small) {
                Button("Label", style: style)
                Button("Label", icon: gridIcon, style: style)
            }
            HStack(spacing: .small) {
                Button("Label", style: style)
                Button("Label", icon: gridIcon, style: style)
            }
            HStack(spacing: .small) {
                Button("Label", style: style)
                    .idealSize()
                Button(gridIcon, style: style)
                Spacer()
            }
            HStack(spacing: .small) {
                Button("Label", style: style, size: .small)
                    .idealSize()
                Button(gridIcon, style: style, size: .small)
                Spacer()
            }
        }
    }

    @ViewBuilder static func statusButtonStack(_ status: Status) -> some View {
        VStack(spacing: .xSmall) {
            statusButtons(.status(status))
            statusButtons(.status(status, subtle: true))
        }
    }

    @ViewBuilder static func statusButtons(_ style: Button.Style) -> some View {
        HStack(spacing: .xSmall) {
            Group {
                Button("Label", style: style, size: .small)
                Button("Label", icon: gridIcon, style: style, size: .small)
                Button("Label", style: style, size: .small)
                Button(gridIcon, style: style, size: .small)
            }
            .idealSize()

            Spacer(minLength: 0)
        }
    }
}

struct ButtonDynamicTypePreviews: PreviewProvider {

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
        ButtonPreviews.standaloneCombinations
        ButtonPreviews.sizing
        ButtonPreviews.buttons(.primary)
    }
}

public struct SingleTapButtonModifier: ViewModifier {
  @State private var tapped = false
  public func body(content: Content) -> some View {
    content.simultaneousGesture(
      TapGesture()
        .onEnded { _ in
          guard !tapped else { return }
          tapped = true
          buttonAction()
        }).disabled(tapped)
  }
  private func buttonAction() {
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
      tapped = false
    }
  }
}

public extension View {
   func disableMultiTap() -> some View {
    self.modifier(SingleTapButtonModifier())
  }
}

/// Opposite-colour label for brand-filled native buttons; other buttons keep the system style's colours.
private struct SubtleStatusLabel: ViewModifier {
    let color: UIColor?

    func body(content: Content) -> some View {
        if let color {
            content.foregroundStyle(Color(uiColor: color))
        } else {
            content
        }
    }
}

private struct BrandFilledLabel: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn {
            content.foregroundStyle(Color(uiColor: .systemBackground))
        } else {
            content
        }
    }
}
