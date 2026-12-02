import SwiftUI

/// Prompts users to take or complete an action.
/// Native variant: iOS 26 shows the existing Liquid Glass alone (clear background, no extra shadow);
/// earlier iOS uses the system grouped background. For a real system alert prefer `.alert` /
/// `.confirmationDialog`.
public struct Dialog: View {

    public static let shadowColor = Color.inkNormal

    @Environment(\.zuperVariant) private var variant
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
        VStack(alignment: .leading, spacing: .large) {
            nativeIllustration
            VStack(alignment: .leading, spacing: .xxSmall) {
                Text(title, size: .headline, color: .primary)
                    .accessibility(.dialogTitle)
                Text(description, size: .subheadline, color: .secondary)
                    .accessibility(.dialogDescription)
            }
            .padding(.horizontal, 14)
            modernButtons
        }
        .padding(.top, .large)
        .padding([.horizontal, .bottom], .medium)
        .frame(width: NativeMetrics.alertWidth)
        .modifier(NativeAlertSurface())
    }

    /// The primary action's style: grey like every alert button, red text when destructive.
    private var primaryNativeStyle: Button.Style {
        style == .destructive ? .status(.critical, subtle: true) : .neutral
    }

    @ViewBuilder private var modernButtons: some View {
        switch buttonConfiguration {
        case .primary(let primary):
            Button(primary.label, style: primaryNativeStyle, action: primary.action)
        case .primaryAndSecondary(let primary, let secondary):
            // Cancel-like action first, preferred last; stacked (preferred on top) at accessibility sizes.
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: .xSmall) {
                    Button(primary.label, style: primaryNativeStyle, action: primary.action)
                    Button(secondary.label, style: .neutral, action: secondary.action)
                }
            } else {
                HStack(spacing: .xSmall) {
                    Button(secondary.label, style: .neutral, action: secondary.action)
                    Button(primary.label, style: primaryNativeStyle, action: primary.action)
                }
            }
        case .primarySecondaryAndTertiary(let primary, let secondary, let tertiary):
            VStack(spacing: .xSmall) {
                Button(primary.label, style: primaryNativeStyle, action: primary.action)
                Button(secondary.label, style: .neutral, action: secondary.action)
                Button(tertiary.label, style: .neutral, action: tertiary.action)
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
