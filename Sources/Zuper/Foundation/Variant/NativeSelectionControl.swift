import SwiftUI

/// Native variant of ``Checkbox`` and ``Radio`` (IOS-4997, decision N1, approved 2 Dec 2026). iOS has no checkbox or radio
/// control; its selection indicator (Reminders, Photos, Mail) is `checkmark.circle.fill` in the tint when
/// on and `circle` when off. The label is `.body`; a description is `.footnote` secondary.
/// Apple's selection indicator (Mail, Photos, Reminders): a blue tick in a filled circle when on, an empty circle when
/// off. System blue whatever the app tint, like ListChoice checkmarks (review 23/33).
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
                    // Apple's List selection circle is 21 pt (measured on iOS 27.2): the .title2 symbol.
                    .font(.title2)
                    .foregroundStyle(isOn ? AnyShapeStyle(Color(uiColor: .systemBlue)) : AnyShapeStyle(.tertiary))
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
