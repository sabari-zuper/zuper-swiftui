import SwiftUI

/// Offers a control to toggle a setting on or off.
///
/// Native variant: SwiftUI `Toggle` (label hidden) in system green, the iOS default. It is set
/// explicitly because an app-wide tint (e.g. black) would otherwise colour the switch.
public struct Switch: View {

    @Environment(\.zuperVariant) private var variant
    @Binding private var isOn: Bool
    let isEnabled: Bool
    let accessibilityLabel: String?

    /// Apple's switch in every variant (review 22/33, decision S1): SwiftUI `Toggle` in system green, as the app
    /// already uses everywhere (it had replaced the old blue capsule with its own ZSwitch). The label is hidden; pass
    /// `accessibilityLabel` (the row's title) so VoiceOver doesn't read an unnamed switch.
    public var body: some View {
        Toggle(accessibilityLabel ?? "", isOn: $isOn)
            .labelsHidden()
            .tint(Color(uiColor: .systemGreen))
            .disabled(isEnabled == false)
            .legacyRowAccessory(overflow: variant == .native ? 6.3 : 0)
    }

    /// Creates a Zuper Switch: Apple's green switch.
    /// - Parameters:
    ///   - isOn: Two-way binding to the state.
    ///   - isEnabled: When `false`, the switch dims and ignores taps.
    ///   - accessibilityLabel: VoiceOver name (the row's title); the switch shows no text of its own.
    public init(isOn: Binding<Bool>, isEnabled: Bool = true, accessibilityLabel: String? = nil) {
        self._isOn = isOn
        self.isEnabled = isEnabled
        self.accessibilityLabel = accessibilityLabel
    }
}

// MARK: - Previews
struct SwitchPreviews: PreviewProvider {
    
    static var previews: some View {
        PreviewWrapper {
            zuper
            standalone
            storybook
            storybook
                .preferredColorScheme(.dark)
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var zuper: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Text("Zuper Switch", size: .title, weight: .bold)
            Switch(isOn: .constant(true), isEnabled: true)
            Switch(isOn: .constant(false), isEnabled: true)
            
            Switch(isOn: .constant(true), isEnabled: false)
            Switch(isOn: .constant(false), isEnabled: false)
        }.previewDisplayName("Zuper Switch")
    }
    
    static var standalone: some View {
        StateWrapper(initialState: true) { state in
            Switch(isOn: state)
        }
    }
    
    static var storybook: some View {
        VStack(spacing: .large) {
            HStack(spacing: .large) {
                switchView(isOn: true)
                switchView(isOn: true, hasIcon: true)
                switchView(isOn: true, isEnabled: false)
                switchView(isOn: true, hasIcon: true, isEnabled: false)
            }
            HStack(spacing: .large) {
                switchView(isOn: false)
                switchView(isOn: false, hasIcon: true)
                switchView(isOn: false, isEnabled: false)
                switchView(isOn: false, hasIcon: true, isEnabled: false)
            }
        }
    }
    
    static var snapshot: some View {
        storybook
            .padding(.medium)
    }
    
    static func switchView(isOn: Bool, hasIcon: Bool = false, isEnabled: Bool = true) -> some View {
        StateWrapper(initialState: isOn) { isOnState in
            Switch(isOn: isOnState, isEnabled: isEnabled)
        }
    }
}

struct SwitchDynamicTypePreviews: PreviewProvider {
    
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
        SwitchPreviews.storybook
    }
}
