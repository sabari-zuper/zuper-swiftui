import SwiftUI

/// The native form row behind ``InputField`` and ``DropDown`` (IOS-4997, decision N2, approved 2 Dec 2026).
/// Matches a SwiftUI `Form` row (`LabeledContent { TextField }`) measured on iOS 17.5 / 26.5 / 27.2: the
/// field follows the label with system spacing, the row uses the system row insets and height
/// (``NativeMetrics``), a row without a label is a placeholder-only row, and the label moves above the
/// field when it doesn't fit or at accessibility sizes. No box of its own: place rows in a
/// `Card(style: .grouped)`, which is the section. A message shows below as a footnote aligned with the row
/// text (errors in red), like a `Form` section footer.
struct NativeFormRow<Field: View>: View {

    let label: String
    let message: Message?
    let isDisabled: Bool
    @ViewBuilder let field: Field

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Narrowest useful field; below this the label moves above the field.
    private let minimumFieldWidth: CGFloat = 120

    var body: some View {
        VStack(alignment: .leading, spacing: .xSmall) {
            row
                .padding(.horizontal, NativeMetrics.rowInset)
                .padding(.vertical, NativeMetrics.rowVerticalPadding)
                .frame(minHeight: NativeMetrics.rowMinHeight)
                .opacity(isDisabled ? 0.4 : 1)
            if let message, message.isEmpty == false {
                Text(message.description, size: .footnote, color: .custom(message.nativeUIColor))
                    .padding(.horizontal, NativeMetrics.rowInset)
                    .padding(.bottom, .small)
                    .accessibility(.fieldMessage)
            }
        }
    }

    @ViewBuilder private var row: some View {
        if label.isEmpty {
            field
        } else if dynamicTypeSize.isAccessibilitySize {
            stacked
        } else {
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(label, size: .body, color: .primary)
                        .fixedSize()
                    field
                        .frame(minWidth: minimumFieldWidth, maxWidth: .infinity, alignment: .leading)
                }
                stacked
            }
        }
    }

    private var stacked: some View {
        // As a system Form row at accessibility sizes: label in `.body` primary, the field below it.
        VStack(alignment: .leading, spacing: .xxxSmall) {
            Text(label, size: .body, color: .primary)
            field
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
