import SwiftUI

/// Native variant of ``Checkbox`` and ``Radio`` (IOS-4997, decision N1, approved 2 Dec 2026). iOS has no checkbox or radio
/// control; its selection indicator (Reminders, Photos, Mail) is `checkmark.circle.fill` in the tint when
/// on and `circle` when off. The label is `.body`; a description is `.footnote` secondary.
struct NativeSelectionControl: View {

    let title: String
    let description: String
    let isOn: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        SwiftUI.Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: .small) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                    .accessibilityHidden(true)
                if title.isEmpty == false || description.isEmpty == false {
                    VStack(alignment: .leading, spacing: .xxxSmall) {
                        if title.isEmpty == false {
                            Text(title, size: .body, color: .primary)
                        }
                        if description.isEmpty == false {
                            Text(description, size: .footnote, color: .secondary)
                        }
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.4 : 1)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
