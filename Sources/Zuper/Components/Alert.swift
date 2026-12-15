import SwiftUI

public enum AlertButtons {
    case none
    case primary(Button.Content)
    case secondary(Button.Content)
    case primaryAndSecondary(Button.Content, Button.Content)

    public var isVisible: Bool {
        switch self {
            case .primary, .secondary, .primaryAndSecondary:    return true
            case .none:                                         return false
        }
    }
}

/// Breaks the main user flow to present information.
///
/// There are times when just simple information isn’t enough and the user needs
/// to take additional steps to resolve the problem or get additional details.
///
/// In such cases, provide additional actions for your message.
/// Alerts use special status buttons to match the button color with the alert color.
///
/// Use at most two actions in each Alert: one primary and one subtle.
/// - Important: Component expands horizontally unless prevented by `fixedSize` or `idealSize` modifier.
/// Native variant: with no or one action a compact message on the card colour (title3 status icon, headline title,
/// secondary message, the action as text; N10); with two buttons laid out like TipKit's `TipView` (N8). iOS has no
/// inline alert; blocking alerts are `.alert` / `.confirmationDialog`.
public struct Alert<Content: View>: View {

    @Environment(\.idealSize) var idealSize
    @Environment(\.zuperVariant) private var variant
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// TipView's icon: a 38 pt glyph in a 50 pt frame, the same at every text size (measured on 27.2, review 29/33).
    private let tipIconSize: CGFloat = 38
    private let tipIconFrame: CGFloat = 50

    private var isNative: Bool { variant == .native }

    let title: String
    let description: String
    let iconContent: Icon.Content
    let buttons: AlertButtons
    let status: Status
    let isSuppressed: Bool
    let applyStatusColor: Bool
    @ViewBuilder let content: Content

    public var body: some View {
        if isNative { nativeBody } else { zuperBody }
    }

    /// Native: messages with two buttons are laid out like TipKit's `TipView` (`tipBody`); messages with no or one
    /// action use the compact inline layout (`compactBody`, DS-3 / IOS-5119), because TipView's 38 pt icon and full-width
    /// capsule made inline errors dominate dense screens such as Home.
    @ViewBuilder private var nativeBody: some View {
        if case .primaryAndSecondary = buttons { tipBody } else { compactBody }
    }

    /// Compact inline message: a `.title3` status icon, `.headline` title, secondary `.subheadline` message and the
    /// action as text (readable red for critical, system blue otherwise: tappable text is blue).
    private var compactBody: some View {
        HStack(alignment: .top, spacing: 10) {
            if iconContent.isEmpty == false {
                Group {
                    if case let .sfSymbol(name, _, _) = iconContent {
                        Image(systemName: name).font(.title3).symbolRenderingMode(.monochrome)
                    } else {
                        Icon(content: iconContent, size: .default)
                    }
                }
                .foregroundStyle(status.nativeColor)
                .accessibility(.alertIcon)
            }
            VStack(alignment: .leading, spacing: 2) {
                if title.isEmpty == false {
                    Text(title, size: .headline, color: applyStatusColor ? .custom(status.nativeTintedTextColor) : .primary)
                        .accessibility(.alertTitle)
                }
                if description.isEmpty == false {
                    ZText(description, size: .subheadline,
                          color: .custom(applyStatusColor ? status.nativeTintedTextColor : .secondaryLabel))
                        .accessibility(.alertDescription)
                }
                content
                compactAction
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity, alignment: .leading)
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: NativeMetrics.sectionCornerRadius, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var compactAction: some View {
        switch buttons {
        case .primary(let action), .secondary(let action):
            SwiftUI.Button(action: action.action) {
                SwiftUI.Text(action.label).font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(Color(uiColor: status == .critical ? status.nativeTintedTextColor : .systemBlue))
            .padding(.top, 6)
            .accessibility({ if case .primary = buttons { return .alertButtonPrimary }; return .alertButtonSecondary }())
        case .none, .primaryAndSecondary:
            EmptyView()
        }
    }

    /// Two buttons: laid out like TipKit's `TipView`, iOS's inline message: a card in the system card colour, a large
    /// status-coloured icon, a `.headline` title over a secondary `.subheadline` message, and large capsule
    /// buttons with the primary action last (review 29/33).
    private var tipBody: some View {
        VStack(alignment: .leading, spacing: 16) {
            // At accessibility sizes the icon moves above the text, as TipView does.
            let header = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                : AnyLayout(HStackLayout(alignment: .top, spacing: 6))
            header {
                if iconContent.isEmpty == false {
                    nativeIcon
                        .foregroundStyle(status.nativeColor)
                        // Top-aligned in the frame as TipView (a triangle's top sits as high as a circle's): the
                        // glyph's ink starts 6 pt down at 38 pt, its own frame adds the rest.
                        .padding(.top, tipIconSize * 0.07)
                        .frame(width: tipIconFrame, height: tipIconFrame, alignment: .top)
                        .accessibility(.alertIcon)
                }
                if isHeaderEmpty == false {
                    VStack(alignment: .leading, spacing: tipTitleSpacing) {
                        if title.isEmpty == false {
                            Text(title, size: .headline, color: applyStatusColor ? .custom(status.nativeTintedTextColor) : .primary)
                                .accessibility(.alertTitle)
                        }
                        if description.isEmpty == false {
                            ZText(description, size: .subheadline,
                                  color: .custom(applyStatusColor ? status.nativeTintedTextColor : .secondaryLabel))
                                .accessibility(.alertDescription)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 5 / 3)
                }
            }
            content
            if buttons.isVisible {
                // Primary last side by side, first when stacked (accessibility sizes); semibold, as TipView's actions.
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(spacing: 10) { nativePrimaryButton; nativeSecondaryButton }
                        .fontWeight(.semibold)
                } else {
                    HStack(spacing: 10) { nativeSecondaryButton; nativePrimaryButton }
                        .fontWeight(.semibold)
                }
            }
        }
        .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity, alignment: .leading)
        .padding(16)
        .background(Color(uiColor: .secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: NativeMetrics.sectionCornerRadius, style: .continuous))
        // TipView's rim: a soft 1 pt line, light and dark.
        .overlay(
            RoundedRectangle(cornerRadius: NativeMetrics.sectionCornerRadius, style: .continuous)
                .strokeBorder(Color(uiColor: .separator).opacity(0.25), lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
    }

    /// Title to message: 4 pt on iOS 27, 8 pt on iOS 26 (TipView, measured on 27.2 / 26.5).
    private var tipTitleSpacing: CGFloat {
        if #available(iOS 27, *) { return 4 }
        if #available(iOS 26, *) { return 8 }
        return 4
    }

    @ViewBuilder private var nativePrimaryButton: some View {
        switch buttons {
        case .primary(let primary), .primaryAndSecondary(let primary, _):
            Button(primary.label, style: primaryButtonStyle, size: .default, action: primary.action)
                .accessibility(.alertButtonPrimary)
        case .none, .secondary:
            EmptyView()
        }
    }

    @ViewBuilder private var nativeSecondaryButton: some View {
        switch buttons {
        case .secondary(let secondary), .primaryAndSecondary(_, let secondary):
            Button(secondary.label, style: secondaryButtonStyle, size: .default, action: secondary.action)
                .accessibility(.alertButtonSecondary)
        case .none, .primary:
            EmptyView()
        }
    }

    @ViewBuilder private var nativeIcon: some View {
        if case let .sfSymbol(name, _, _) = iconContent {
            Image(systemName: name).font(.system(size: tipIconSize)).symbolRenderingMode(.monochrome)
        } else {
            Icon(content: iconContent, size: .prominent)
        }
    }

    private var zuperBody: some View {
        HStack(alignment: .firstTextBaseline, spacing: .xSmall) {
            Icon(content: iconContent, size: .default)
                .foregroundColor(isNative ? status.nativeColor : status.color)
                .accessibility(.alertIcon)
            
            VStack(alignment: .leading, spacing: .medium) {
                if isHeaderEmpty == false {
                    VStack(alignment: .leading, spacing: .xxSmall) {
                        Text(title, color: applyStatusColor ? .custom(isNative ? status.nativeUIColor : status.uiColor) : .inkDark,
                             weight: isNative ? .semibold : .bold)
                            .accessibility(.alertTitle)
                        ZText(description, color: applyStatusColor ? .custom(status.uiColor) : .inkDark)
                            .accessibility(.alertDescription)
                    }
                }
                
                content
                
                switch buttons {
                case .primary, .secondary, .primaryAndSecondary:
                    // Keeping the identity of buttons for correct animations
                    buttonsView
                case .none:
                    EmptyView()
                }
            }
        }
        .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity, alignment: .leading)
        .padding([.vertical, .trailing], .medium)
        .padding(.leading, iconContent.isEmpty ? .medium : .small)
        .modifier(AlertSurface(isNative: isNative, zuperBackground: background, nativeBackground: nativeBackground))
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder var buttonsView: some View {
        HStack(alignment: .top, spacing: .small) {
            switch buttons {
                case .primary(let primaryButton),
                     .primaryAndSecondary(let primaryButton, _):
                    Button(primaryButton.label, style: primaryButtonStyle, size: .small, action: primaryButton.action)
                        .accessibility(.alertButtonPrimary)
                case .none, .secondary:
                    EmptyView()
            }

            switch buttons {
                case .secondary(let secondaryButton),
                     .primaryAndSecondary(_, let secondaryButton):
                    Button(secondaryButton.label, style: secondaryButtonStyle, size: .small, action: secondaryButton.action)
                        .accessibility(.alertButtonSecondary)
                case .none, .primary:
                    EmptyView()
            }
        }
    }

    private var nativeBackground: Color {
        isSuppressed ? Color(uiColor: .secondarySystemGroupedBackground) : status.nativeColor.opacity(0.15)
    }

    @ViewBuilder var background: some View {
        backgroundColor
            .overlay(
                RoundedRectangle(cornerRadius: BorderRadius.iOS26)
                    .strokeBorder(strokeColor, lineWidth: 1)
            )
//            .overlay(
//                status.color
//                    .frame(width: 3),
//                alignment: .leading
//            )
    }
    
    var backgroundColor: Color {
        switch (status, isSuppressed) {
            case (_, true):             return .cloudLight
            case (.info, _):            return .blueLight
            case (.success, _):         return .greenLight
            case (.warning, _):         return .orangeLight
            case (.critical, _):        return .redLight
        }
    }

    var strokeColor: Color {
        switch (status, isSuppressed) {
            case (_, true):             return .cloudLightHover
            case (.info, _):            return .blueLightHover
            case (.success, _):         return .greenLightHover
            case (.warning, _):         return .orangeLightHover
            case (.critical, _):        return .redLightHover
        }
    }

    var textColor: UIColor {
        switch status {
            case .info:     return .blueDark
            case .success:  return .greenDark
            case .warning:  return .orangeDark
            case .critical: return .redDark
        }
    }

    var primaryButtonStyle: Zuper.Button.Style {
        .status(status, subtle: false)
    }

    var secondaryButtonStyle: Zuper.Button.Style {
        isSuppressed
            ? .secondary
            : .status(status, subtle: true)
    }

    var isHeaderEmpty: Bool {
        title.isEmpty && description.isEmpty
    }
}

// MARK: - Inits
public extension Alert {
    
    /// Creates Zuper Alert component including custom content.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        buttons: AlertButtons = .none,
        status: Status = .info,
        isSuppressed: Bool = false,
        applyStatusColor: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.description = description
        self.iconContent = icon
        self.buttons = buttons
        self.status = status
        self.isSuppressed = isSuppressed
        self.content = content()
        self.applyStatusColor = applyStatusColor
    }
    
    /// Creates Zuper Alert component.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        buttons: AlertButtons = .none,
        status: Status = .info,
        isSuppressed: Bool = false,
        applyStatusColor: Bool = false
    ) where Content == EmptyView {
        self.init(
            title,
            description: description,
            icon: icon,
            buttons: buttons,
            status: status,
            isSuppressed: isSuppressed,
            applyStatusColor: applyStatusColor,
            content: { EmptyView() }
            
        )
    }
}

// MARK: - Previews
struct AlertPreviews: PreviewProvider {

    static let title = "Title"
    static let description = """
        The main description message of this Alert component should be placed here.
        """
    static let primaryAndSecondaryConfiguration = AlertButtons.primaryAndSecondary("Primary", "Secondary")
    static let primaryConfiguration = AlertButtons.primary("Primary")
    static let secondaryConfiguration = AlertButtons.secondary("Secondary")

    static var previews: some View {
        PreviewWrapper {
            standalone

            basic
            basicNoIcon
            suppressed
            suppressedNoIcon

            primaryButtonOnly
            noButtons
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }

    static var standalone: some View {
        Alert(
            "Alert with very very very very very very very very very very very long and <u>multiline</u> title",
            description: description,
            icon: gridIcon,
            buttons: primaryAndSecondaryConfiguration
        ) {
            contentPlaceholder
        }
    }

    static var basic: some View {
        alerts(showIcons: true, isSuppressed: false)
    }

    static var basicNoIcon: some View {
        alerts(showIcons: false, isSuppressed: false)
    }

    static var suppressed: some View {
        alerts(showIcons: true, isSuppressed: true)
    }

    static var suppressedNoIcon: some View {
        alerts(showIcons: false, isSuppressed: true)
    }

    static func alert(_ title: String, status: Status, icon: Icon.Content, isSuppressed: Bool) -> some View {
        Alert(
            title,
            description: description,
            icon: icon,
            buttons: primaryAndSecondaryConfiguration,
            status: status,
            isSuppressed: isSuppressed
        )
    }

    static func alerts(showIcons: Bool, isSuppressed: Bool) -> some View {
        VStack(spacing: .medium) {
            alert("Informational message", status: .info, icon: showIcons ? .infoCircle : .none, isSuppressed: isSuppressed)
            alert("Success message", status: .success, icon: showIcons ? .checkCircle : .none, isSuppressed: isSuppressed)
            alert("Warning message", status: .warning, icon: showIcons ? .alertCircle : .none, isSuppressed: isSuppressed)
            alert("Critical message", status: .critical, icon: showIcons ? .alertCircle : .none, isSuppressed: isSuppressed)
        }
    }

    static var primaryButtonOnly: some View {
        VStack(spacing: .medium) {
            Alert(title, description: description, icon: .infoCircle, buttons: Self.primaryConfiguration)
            Alert(description: description, icon: .infoCircle, buttons: Self.primaryConfiguration)
            Alert(title, description: description, buttons: Self.primaryConfiguration)
            Alert(description: description, buttons: Self.primaryConfiguration)
            Alert( title, icon: .infoCircle, buttons: Self.primaryConfiguration)
            Alert(title, buttons: Self.primaryConfiguration)
            Alert(icon: .infoCircle, buttons: Self.primaryConfiguration)
            Alert(buttons: Self.primaryConfiguration)
            Alert("Intrinsic width", buttons: Self.primaryConfiguration)
                .idealSize(horizontal: true, vertical: false)
        }
        .previewDisplayName("Primary buttons")
    }
    
    static var noButtons: some View {
        VStack(spacing: .medium) {
            Alert(title, description: description, icon: .infoCircle)
            Alert(title, description: description)
            Alert(title) {
                contentPlaceholder
            }
            Alert {
                contentPlaceholder
            }
            Alert(title, icon: .infoCircle)
            Alert(icon: .infoCircle)
            Alert(title)
            Alert()
            Alert("Intrinsic width")
                .idealSize(horizontal: true, vertical: false)
        }
        .previewDisplayName("No buttons")
    }

    static var storybook: some View {
        LazyVStack(alignment: .leading, spacing: .large) {
            basic
            basicNoIcon
            suppressed
            suppressedNoIcon
        }
    }

    static var storybookMix: some View {
        LazyVStack(alignment: .leading, spacing: .large) {
            primaryButtonOnly
            noButtons
        }
    }

    static var storybookLive: some View {
        StateWrapper(initialState: primaryAndSecondaryConfiguration) { buttons in
            VStack(spacing: .large) {
                Alert(
                    title,
                    description: description,
                    icon: .infoCircle,
                    buttons: buttons.wrappedValue
                )

                Button("Toggle buttons") {
                    withAnimation(.spring()) {
                        switch buttons.wrappedValue {
                            case .none:                     buttons.wrappedValue = primaryConfiguration
                            case .primary:                  buttons.wrappedValue = secondaryConfiguration
                            case .secondary:                buttons.wrappedValue = primaryAndSecondaryConfiguration
                            case .primaryAndSecondary:      buttons.wrappedValue = .none
                        }
                    }
                }
            }
            .animation(.default, value: buttons.wrappedValue.isVisible)
        }
    }

    static var snapshot: some View {
        standalone
            .padding(.medium)
    }

    /// Inline messages with one or no action (native: the compact layout, DS-3 / IOS-5119).
    static var inlineSnapshot: some View {
        VStack(spacing: .medium) {
            Alert("Failed", description: "Login to the telephony service failed. Please try again.",
                  icon: .sfSymbol("exclamationmark.circle.fill", color: nil), buttons: .primary("Retry"), status: .critical)
            Alert("Punch in first", description: "Punch in before you start this job.",
                  icon: .sfSymbol("exclamationmark.triangle.fill", color: nil), buttons: .secondary("Punch in"), status: .warning)
            Alert("Multi-trade proposal", description: "The first group is the primary trade.",
                  icon: .sfSymbol("info.circle.fill", color: nil), status: .info)
            Alert("Missing data", description: "Add a customer to continue.",
                  icon: .sfSymbol("xmark.octagon.fill", color: nil), status: .critical, applyStatusColor: true)
        }
        .padding(.medium)
    }
}

struct AlertDynamicTypePreviews: PreviewProvider {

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
        AlertPreviews.standalone
    }
}

/// `.zuper` keeps the exact 3.0.13 modifiers (`.background` + `.cornerRadius`), so its pixels match.
private struct AlertSurface<ZuperBackground: View>: ViewModifier {
    let isNative: Bool
    let zuperBackground: ZuperBackground
    let nativeBackground: Color

    func body(content: Content) -> some View {
        if isNative {
            content
                .background(nativeBackground)
                .clipShape(RoundedRectangle(cornerRadius: NativeMetrics.sectionCornerRadius, style: .continuous))
        } else {
            content
                .background(zuperBackground)
                .cornerRadius(BorderRadius.iOS26)
        }
    }
}
