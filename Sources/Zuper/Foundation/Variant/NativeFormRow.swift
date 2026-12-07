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
    /// Colour of `<ref>` parts of the label (the required asterisk); system red when the app passes Zuper red.
    var labelAccentColor: UIColor? = nil
    let message: Message?
    let isDisabled: Bool
    /// Drawn after the row, centred on it (a NavigationLink chevron stays at the trailing edge when the row stacks).
    var accessory: AnyView? = nil
    @ViewBuilder let field: Field

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.isInNativeSection) private var isInSection
    @ScaledMetric(relativeTo: .body) private var scaledPadding = NativeMetrics.rowVerticalPadding

    /// Narrowest useful field; below this the label moves above the field.
    private let minimumFieldWidth: CGFloat = 120

    var body: some View {
        VStack(alignment: .leading, spacing: .xSmall) {
            HStack(spacing: 0) {
                row
                accessory
            }
                .padding(.horizontal, NativeMetrics.rowInset)
                .padding(.vertical, NativeMetrics.rowVerticalPadding(scaled: scaledPadding) - formRowTrim)
                .frame(minHeight: NativeMetrics.rowMinHeight)
                .opacity(isDisabled ? 0.4 : 1)
                .preference(key: NativeSectionFooter.Key.self, value: sectionFooter)
            if let message, message.isEmpty == false, isInSection == false {
                Text(message.description, size: .footnote, color: .custom(message.nativeUIColor))
                    .padding(.horizontal, NativeMetrics.rowInset)
                    .padding(.bottom, .small)
                    .accessibility(.fieldMessage)
            }
        }
    }

    /// Inside a native ``Card`` the message is the section footer, drawn by the card below itself.
    private var sectionFooter: [NativeSectionFooter] {
        guard isInSection, let message, message.isEmpty == false else { return [] }
        return [NativeSectionFooter(text: message.description, color: message.nativeUIColor)]
    }

    /// iOS 17: the text field's own height makes the row taller than Apple's 44 pt Form row (review 26/33).
    private var formRowTrim: CGFloat {
        if #available(iOS 26, *) { return 0 }
        return 0.5
    }

    @ViewBuilder private var row: some View {
        if label.isEmpty {
            field
        } else if dynamicTypeSize.isAccessibilitySize {
            stacked
        } else {
            ViewThatFits(in: .horizontal) {
                HStack {
                    labelText
                        .fixedSize()
                    field
                        .frame(minWidth: minimumFieldWidth, maxWidth: .infinity, alignment: .leading)
                }
                stacked
            }
        }
    }

    /// The label as ZText, so `<ref>*</ref>` (the app's required asterisk, `mandatorySymbol`) renders in the accent
    /// colour instead of as raw tags (review 26/33).
    private var labelText: some View {
        ZText(label, size: .body, color: .primary, accentColor: nativeAccent)
    }

    private var nativeAccent: UIColor {
        guard let labelAccentColor else { return .systemRed }
        return labelAccentColor == .redNormal ? .systemRed : labelAccentColor
    }

    private var stacked: some View {
        // As a system Form row at accessibility sizes: label in `.body` primary, the field below it.
        // Label to value 3.7 pt, as a stacked Form row at accessibility sizes (measured on 27.2 / 26.5, review 26/33).
        VStack(alignment: .leading, spacing: 3.7) {
            labelText
            field
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A row message a native ``Card`` shows below itself, as a `Form` section footer.
struct NativeSectionFooter: Equatable {
    let text: String
    let color: UIColor

    struct Key: PreferenceKey {
        static let defaultValue: [NativeSectionFooter] = []
        static func reduce(value: inout [NativeSectionFooter], nextValue: () -> [NativeSectionFooter]) {
            value += nextValue()
        }
    }
}

extension EnvironmentValues {
    /// Set by a native ``Card`` so its form rows hand their messages to it.
    @Entry var isInNativeSection = false
}
