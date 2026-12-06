import SwiftUI

/// Prompts users to take or complete an action.
/// Native variant: iOS 26 shows the existing Liquid Glass alone (clear background, no extra shadow);
/// earlier iOS uses the system grouped background. For a real system alert prefer `.alert` /
/// `.confirmationDialog`.
public struct Dialog: View {

    public static let shadowColor = Color.inkNormal

    @Environment(\.zuperVariant) private var variant
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Alert spacing grows with the text, as the system alert's (accessibility sizes).
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

   // let illustration: Illustration.Image
    let title: String
    let description: String
    let style: Style
    let alignment: HorizontalAlignment
    let buttonConfiguration: Buttons
    let imgName: String
    let bundle: Bundle
    let layout: Illustration.Layout

    public var body: some View {
        if variant == .native {
            nativeBody
        } else {
            zuperBody
        }
    }

    /// Native: the system alert, measured on iOS 17.5 / 26.5 / 27.2 (audit). iOS 26+: 320 pt Liquid Glass
    /// panel, leading `.headline` title and `.subheadline` message, grey capsule buttons side by side
    /// (stacked at accessibility sizes or with three). Before iOS 26: the 270 pt centred alert with
    /// hairline-separated text buttons. Destructive actions use red text, as `role: .destructive`.
    /// Zuper's optional illustration stays on top.
    @ViewBuilder private var nativeBody: some View {
        Group {
            if #available(iOS 26, *) {
                modernAlert
            } else {
                legacyAlert
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.2).ignoresSafeArea())
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var nativeIllustration: some View {
        if imgName.isEmpty == false {
            IllustrationImage(name: imgName, bundle: bundle, layout: layout)
                .frame(maxWidth: .infinity)
        }
    }

    private var modernAlert: some View {
        VStack(alignment: .leading, spacing: alertButtonsSpacing) {
            nativeIllustration
            VStack(alignment: .leading, spacing: 7.5 * textScale) {
                Text(title, size: .headline, color: .primary)
                    .accessibility(.dialogTitle)
                Text(description, size: .subheadline, color: .secondary)
                    .accessibility(.dialogDescription)
            }
            .padding(.horizontal, 14)
            modernButtons
        }
        .padding(.top, alertTopPadding)
        .padding(.horizontal, .medium)
        .padding(.bottom, alertBottomPadding)
        // At accessibility sizes the system alert widens to the screen, 12 pt from each edge.
        .frame(width: dynamicTypeSize.isAccessibilitySize ? nil : NativeMetrics.alertWidth)
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : nil)
        .modifier(NativeAlertSurface())
        .padding(.horizontal, dynamicTypeSize.isAccessibilitySize ? 12 : 0)
    }

    // System alert metrics measured against `.alert` on 27.2 / 26.5 (review 30/33): title to message 7.5 pt, 48 pt
    // capsule buttons in `primary` at 13 % (11.5 % on 26) with a medium label, top inset 20 pt (24 on 26).
    private var alertTopPadding: CGFloat {
        if #available(iOS 27, *) { return 20 }
        return 24
    }
    private var alertBottomPadding: CGFloat {
        if #available(iOS 27, *) { return 14 }
        return 16
    }
    private var alertButtonsSpacing: CGFloat {
        if #available(iOS 27, *) { return 20.3 }
        return 18.6
    }
    private var alertButtonPadding: CGFloat {
        if #available(iOS 27, *) { return 13 }
        return 12
    }
    private var alertButtonFill: Double {
        if #available(iOS 27, *) { return 0.13 }
        return 0.115
    }

    /// A system alert button: grey capsule, medium label; red text for a destructive primary (`role: .destructive`).
    private func alertButton(_ content: Button.Content, isPrimary: Bool, id: AccessibilityID) -> some View {
        SwiftUI.Button(action: content.action) {
            SwiftUI.Text(content.label)
                .font(.body.weight(.medium))
                .multilineTextAlignment(.center)
                // 13 pt (12 on iOS 26, taller body lines) around one line of body = 48 pt; the button grows with the
                // text (69 pt at accessibility XL),
                // a capsule at the default size and a 24 pt rounded rectangle when taller, as Apple's.
                .padding(.vertical, alertButtonPadding * (1 + (textScale - 1) * 0.6))
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(AlertButtonStyle(fill: alertButtonFill))
        .foregroundStyle(isPrimary && style == .destructive ? Color(uiColor: .systemRed) : .primary)
        .accessibility(id)
    }

    @ViewBuilder private var modernButtons: some View {
        switch buttonConfiguration {
        case .primary(let primary):
            alertButton(primary, isPrimary: true, id: .dialogButtonPrimary)
        case .primaryAndSecondary(let primary, let secondary):
            // Cancel-like action first, preferred last; stacked (preferred on top) at accessibility sizes.
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: .xSmall) {
                    alertButton(primary, isPrimary: true, id: .dialogButtonPrimary)
                    alertButton(secondary, isPrimary: false, id: .dialogButtonSecondary)
                }
            } else {
                HStack(spacing: .xSmall) {
                    alertButton(secondary, isPrimary: false, id: .dialogButtonSecondary)
                    alertButton(primary, isPrimary: true, id: .dialogButtonPrimary)
                }
            }
        case .primarySecondaryAndTertiary(let primary, let secondary, let tertiary):
            VStack(spacing: .xSmall) {
                alertButton(primary, isPrimary: true, id: .dialogButtonPrimary)
                alertButton(secondary, isPrimary: false, id: .dialogButtonSecondary)
                alertButton(tertiary, isPrimary: false, id: .dialogButtonTertiary)
            }
        }
    }

    private var legacyAlert: some View {
        VStack(spacing: 0) {
            VStack(spacing: .xxSmall) {
                nativeIllustration
                Text(title, size: .headline, color: .primary, alignment: .center)
                    .accessibility(.dialogTitle)
                Text(description, size: .footnote, color: .primary, alignment: .center)
                    .accessibility(.dialogDescription)
            }
            .padding(.horizontal, .medium)
            .padding(.vertical, 20)
            SwiftUI.Divider()
            legacyButtons
        }
        .frame(width: 270)
        .modifier(NativeAlertSurface())
    }

    @ViewBuilder private var legacyButtons: some View {
        switch buttonConfiguration {
        case .primary(let primary):
            legacyButton(primary, isCancel: false)
        case .primaryAndSecondary(let primary, let secondary):
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 0) {
                    legacyButton(primary, isCancel: false)
                    SwiftUI.Divider()
                    legacyButton(secondary, isCancel: true)
                }
            } else {
                HStack(spacing: 0) {
                    legacyButton(secondary, isCancel: true)
                    SwiftUI.Divider()
                    legacyButton(primary, isCancel: false)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        case .primarySecondaryAndTertiary(let primary, let secondary, let tertiary):
            VStack(spacing: 0) {
                legacyButton(primary, isCancel: false)
                SwiftUI.Divider()
                legacyButton(secondary, isCancel: false)
                SwiftUI.Divider()
                legacyButton(tertiary, isCancel: true)
            }
        }
    }

    /// A pre-iOS 26 alert button: tinted text, the cancel-like one semibold, destructive in red.
    private func legacyButton(_ content: Button.Content, isCancel: Bool) -> some View {
        SwiftUI.Button(action: content.action) {
            SwiftUI.Text(content.label)
                .fontWeight(isCancel ? .semibold : .regular)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .foregroundStyle(style == .destructive && isCancel == false ? SwiftUI.Color.red : .accentColor)
    }

    private var zuperBody: some View {
        VStack(alignment: alignment, spacing: .medium) {
            IllustrationImage(name: imgName, bundle: bundle, layout: layout)
                .padding(.top, .medium)

            VStack(alignment: alignment, spacing: .xSmall) {
                Text(title, size: .headline, weight: .semibold, alignment: .init(alignment))
                    .accessibilityAddTraits(.isHeader)
                    .accessibility(.dialogTitle)

                Text(description, color: .inkNormal, alignment: .init(alignment))
                    .accessibility(.dialogDescription)
            }

            VStack(spacing: .xSmall) {
                buttons
            }
        }
        .frame(maxWidth: Layout.readableMaxWidth / 2)
        .padding(.medium)
        .modifier(DialogSurface(shape: shape))
        .padding(.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.inkDark.opacity(0.45).edgesIgnoringSafeArea(.all))
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder var buttons: some View {
        switch buttonConfiguration {
            case .primary(let primaryButton),
                 .primaryAndSecondary(let primaryButton, _),
                 .primarySecondaryAndTertiary(let primaryButton, _, _):
                Button(primaryButton.label, style: style.buttonStyle, action: primaryButton.action)
                    .accessibility(.dialogButtonPrimary)
        }

        switch buttonConfiguration {
            case .primary:
                EmptyView()
            case .primaryAndSecondary(_, let secondaryButton),
                 .primarySecondaryAndTertiary(_, let secondaryButton, _):
                ButtonLink(secondaryButton.label, colorStyle: style.buttonLinkStyle, size: .button, action: secondaryButton.action)
                    .accessibility(.dialogButtonSecondary)
        }

        switch buttonConfiguration {
            case .primary:
                EmptyView()
            case .primaryAndSecondary:
                EmptyView()
            case .primarySecondaryAndTertiary(_, _, let tertiaryButton):
                ButtonLink(tertiaryButton.label, colorStyle: style.buttonLinkStyle, size: .button, action: tertiaryButton.action)
                    .accessibility(.dialogButtonTertiary)
        }
    }

    var shape: some InsettableShape {
        RoundedRectangle(cornerRadius: .xMedium)
    }
}

// MARK: - Inits
extension Dialog {

    /// Creates Zuper Dialog component.
    public init(
        imgName: String = "",
        bundle:Bundle = .current,
        title: String = "",
        description: String = "",
        alignment:HorizontalAlignment = .center,
        style: Style = .primary,
        buttons: Buttons,
        layout:Illustration.Layout = .frame(maxHeight: 120)
    ) {
        self.imgName = imgName
        self.bundle = bundle
        self.title = title
        self.description = description
        self.style = style
        self.buttonConfiguration = buttons
        self.layout = layout
        self.alignment = alignment
    }
}

// MARK: - Types
extension Dialog {

    public enum Buttons {
        case primary(Button.Content)
        case primaryAndSecondary(Button.Content, Button.Content)
        case primarySecondaryAndTertiary(Button.Content, Button.Content, Button.Content)
    }

    public enum Style {
        case primary
        case destructive

        public var buttonStyle: Zuper.Button.Style {
            switch self {
                case .primary:              return .primary
                case .destructive:             return .destructive
            }
        }

        public var buttonLinkStyle: Zuper.ButtonLink.ColorStyle {
            switch self {
                case .primary:              return .primary
                case .destructive:             return .destructive
            }
        }
    }
}

// MARK: - Previews
struct DialogPreviews: PreviewProvider {

    static let title1 = "Kiwi.com would like to send you notifications."
    static let title2 = "Do you really want to delete your account?"

    static let description1 = "Notifications may include alerts, sounds, and icon badges."
        + "These can be configured in Settings"
    static let description2 = "This action is irreversible, once you delete your account, it's gone."
        + " It will not affect any bookings in progress."
    
    static var previews: some View {
        PreviewWrapper {
            content
        }
        .previewLayout(.sizeThatFits)
    }

    @ViewBuilder static var content: some View {
        normal
        centered
        critical
        titleOnly
        descriptionOnly
    }

    static var storybook: some View {
        VStack(spacing: 0) {
            content
        }
    }

    static var normal: some View {
        Dialog(
            imgName: "ic_time",
            bundle: .current,
            title: title1,
            description: description1,
            buttons: .primarySecondaryAndTertiary("Main CTA", "Secondary", "Tertiary"),layout: .frame(maxHeight:120)
        )
    }

    static var centered: some View {
        Dialog(
            imgName: "ic_time",
            bundle: .current,
            title: title1,
            description: description1,
            buttons: .primarySecondaryAndTertiary("Main CTA", "Secondary", "Tertiary")
        )
        .background(Color.whiteNormal)
    }

    static var critical: some View {
        Dialog(
            imgName: "ic_time", bundle: .current,
            title: title2,
            description: description2,
            style: .destructive,
            buttons: .primarySecondaryAndTertiary("Main CTA", "Secondary", "Tertiary")
        )
    }

    static var titleOnly: some View {
        Dialog(
            title: title1,
            buttons: .primaryAndSecondary("Main CTA", "Secondary")
        )
    }

    static var descriptionOnly: some View {
        Dialog(
            description: description1,
            buttons: .primary("Main CTA")
        )
    }

    static var snapshot: some View {
        normal
            .background(Color.whiteNormal)
    }
}

struct DialogDynamicTypePreviews: PreviewProvider {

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
        DialogPreviews.normal
    }
}

/// `.zuper` keeps the exact 3.0.13 modifiers so its pixels match.
private struct DialogSurface<S: InsettableShape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        content
            .background(Color.whiteDarker)
            .clipShape(shape)
            .cardGlassEffect()
            .elevation(.modal, shape: .roundedRectangle(borderRadius: .large))
    }
}

/// The system alert surface: Liquid Glass with the system alert radius on iOS 26+, the regular material
/// before (iOS 17 alert radius 14 pt).
private struct NativeAlertSurface: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: .rect(cornerRadius: NativeMetrics.alertCornerRadius))
        } else {
            content.background(.regularMaterial, in: RoundedRectangle(cornerRadius: NativeMetrics.alertCornerRadius,
                                                                       style: .continuous))
        }
    }
}

/// A system alert button: the grey capsule darkens while pressed and the label stays solid, as Apple's alert buttons do
/// (`.plain` would fade the label instead). Review 30/33, F22.
private struct AlertButtonStyle: ButtonStyle {
    let fill: Double

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.primary.opacity(configuration.isPressed ? fill + 0.1 : fill))
            )
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
