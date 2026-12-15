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

/// The card behind a native Alert (`.zuperVariant(.native)`; the default look takes its colour from `status:`).
public enum AlertCardColor {
    /// The card colour, as other Cards: white in light mode, dark grey in dark mode. Default.
    case white
    /// A grey card with a soft 1 pt rim (secondary system background), for a message that should sit back on a white
    /// screen. The same dark grey as `.white` in dark mode.
    case grey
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
/// Native variant: a compact message on a white card (`cardColor:` `.white` or `.grey`): title3 status icon, headline
/// title, secondary message; one action as text (N10), two actions as small capsules, primary last (N13). iOS has no
/// inline alert; blocking alerts are `.alert` / `.confirmationDialog`.
public struct Alert<Content: View>: View {

    @Environment(\.idealSize) var idealSize
    @Environment(\.zuperVariant) private var variant
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isNative: Bool { variant == .native }

    let title: String
    let description: String
    let iconContent: Icon.Content
    let buttons: AlertButtons
    let status: Status
    let isSuppressed: Bool
    let applyStatusColor: Bool
    let cardColor: AlertCardColor
    @ViewBuilder let content: Content

    public var body: some View {
        if isNative { nativeBody } else { zuperBody }
    }

    /// Native: every message uses the compact inline layout (DS-3 / IOS-5119): a full TipView (38 pt icon, full-width
    /// capsules) made inline messages dominate dense screens such as Home. One action is text (N10); two actions are
    /// small capsules, primary last (N13).
    private var nativeBody: some View {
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
                nativeActions
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity, alignment: .leading)
        .padding(14)
        .modifier(NativeAlertCard(color: cardColor))
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var nativeActions: some View {
        switch buttons {
        case .primary(let action), .secondary(let action):
            // One action: text, readable red for critical, system blue otherwise (tappable text is blue; N10).
            SwiftUI.Button(action: action.action) {
                SwiftUI.Text(action.label).font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(Color(uiColor: status == .critical ? status.nativeTintedTextColor : .systemBlue))
            .padding(.top, 6)
            .accessibility({ if case .primary = buttons { return .alertButtonPrimary }; return .alertButtonSecondary }())
        case .primaryAndSecondary(let primary, let secondary):
            // Two actions: small capsules in the status colour, primary last; stacked, primary first, at
            // accessibility sizes (N13).
            let primaryButton = Button(primary.label, style: primaryButtonStyle, size: .small, action: primary.action)
                .accessibility(.alertButtonPrimary)
            let secondaryButton = Button(secondary.label, style: secondaryButtonStyle, size: .small, action: secondary.action)
                .accessibility(.alertButtonSecondary)
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 8) { primaryButton; secondaryButton }
                } else {
                    HStack(spacing: 8) { secondaryButton; primaryButton }
                }
            }
            .idealSize()
            .padding(.top, 10)
        case .none:
            EmptyView()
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
        cardColor: AlertCardColor = .white,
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
        self.cardColor = cardColor
    }
    
    /// Creates Zuper Alert component.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        buttons: AlertButtons = .none,
        status: Status = .info,
        isSuppressed: Bool = false,
        applyStatusColor: Bool = false,
        cardColor: AlertCardColor = .white
    ) where Content == EmptyView {
        self.init(
            title,
            description: description,
            icon: icon,
            buttons: buttons,
            status: status,
            isSuppressed: isSuppressed,
            applyStatusColor: applyStatusColor,
            cardColor: cardColor,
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

    /// Two actions (small capsules, N13) and the grey card (`cardColor: .grey`) for the snapshot gallery.
    static var twoActionSnapshot: some View {
        VStack(spacing: .medium) {
            Alert("Payment pending", description: "A previous payment is still processing.",
                  icon: .sfSymbol("xmark.octagon.fill", color: nil), buttons: .primaryAndSecondary("Retry", "Cancel"), status: .critical)
            Alert("New version available", description: "Update to get the latest job forms.",
                  icon: .sfSymbol("info.circle.fill", color: nil), buttons: .primaryAndSecondary("Update", "Later"), status: .info)
            Alert("Offline", description: "Changes are saved and sent when you are back online.",
                  icon: .sfSymbol("wifi.slash", color: nil), buttons: .primary("Settings"), status: .warning, cardColor: .grey)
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

/// Native Alert card: `.white` is the card colour (as other Cards); `.grey` the secondary system background with a
/// soft rim, so it still shows on a grey grouped screen.
private struct NativeAlertCard: ViewModifier {
    let color: AlertCardColor

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: NativeMetrics.sectionCornerRadius, style: .continuous)
        switch color {
        case .white:
            content.background(Color(uiColor: .secondarySystemGroupedBackground), in: shape)
        case .grey:
            content
                .background(Color(uiColor: .secondarySystemBackground), in: shape)
                .overlay(shape.strokeBorder(Color(uiColor: .separator).opacity(0.25), lineWidth: 1))
        }
    }
}
