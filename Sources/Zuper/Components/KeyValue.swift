import SwiftUI

/// A pair of label and value to display read-only information, built on `LabeledContent`.
///
/// Native variant: `.vertical` is the Contacts pattern (secondary `.subheadline` label above a primary
/// `.body` value); `.horizontal` is the system `LabeledContent` row (iOS Settings pattern). Use
/// ``init(_:size:layout:alignment:value:)`` when the value is a link, button or any other view.
@available(iOS 16.0, *)
public struct KeyValue: View {

    @Environment(\.zuperVariant) private var variant
    @Environment(\.sizeCategory) private var sizeCategory

    let key: String
    let value: String
    let customValue: AnyView?
    let size: Size
    let layout: Layout
    let alignment: HorizontalAlignment

    public var body: some View {
        if isEmpty {
            EmptyView()
        } else if let customValue, isNative {
            // Native: tappable values (Link, Button) are blue, as in Contacts and Settings: the system link
            // colour (system blue, as a Link with the default tint), whatever the app's tint; the value keeps any colour it sets itself (review 9-10/33).
            labeledContent(value: customValue.font(valueFont).tint(Color(uiColor: .systemBlue)))
                .accessibilityElement(children: .combine)
        } else if let customValue {
            // Custom values can be interactive (links, buttons), so VoiceOver keeps them reachable.
            labeledContent(value: customValue.font(valueFont).foregroundStyle(valueStyle))
                .accessibilityElement(children: .combine)
        } else {
            labeledContent(value: valueText)
                .accessibilityElement(children: .ignore)
                .accessibility(label: .init(key))
                .accessibility(value: .init(value))
                .accessibility(addTraits: .isStaticText)
        }
    }

    private func labeledContent(value: some View) -> some View {
        LabeledContent {
            value
                .accessibility(.keyValueValue)
        } label: {
            keyText
                .accessibility(.keyValueKey)
        }
        .labeledContentStyle(ZuperKeyValueStyle(size: size, layout: layout, alignment: alignment, variant: variant))
    }

    private var isNative: Bool { variant == .native }

    @ViewBuilder private var keyText: some View {
        if isNative {
            Text(key, size: size.nativeKeySize(layout), color: layout == .horizontal ? .primary : .secondary,
                 alignment: .init(alignment))
        } else {
            Text(key, size: size.valueSize, color: .inkNormal, alignment: .init(alignment))
        }
    }

    @ViewBuilder private var valueText: some View {
        if isNative {
            Text(value, size: size.nativeValueSize, color: layout == .horizontal ? .secondary : .primary,
                 alignment: .init(alignment))
        } else {
            Text(value, size: size.valueSize, weight: .medium, alignment: .init(alignment))
        }
    }

    /// Font for a custom value view, matching the text value of the same variant.
    private var valueFont: Font {
        isNative
            ? .system(size.nativeValueSize.textStyle)
            : .system(size: size.valueSize.value * sizeCategory.ratio, weight: .medium)
    }

    private var valueStyle: HierarchicalShapeStyle {
        isNative && layout == .horizontal ? .secondary : .primary
    }

    private var isEmpty: Bool {
        key.isEmpty && value.isEmpty && customValue == nil
    }
}

// MARK: - LabeledContent Style
@available(iOS 16.0, *)
struct ZuperKeyValueStyle: LabeledContentStyle {
    let size: KeyValue.Size
    let layout: KeyValue.Layout
    let alignment: HorizontalAlignment
    var variant: ZuperVariant = .zuper
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func makeBody(configuration: Configuration) -> some View {
        // Native, accessibility sizes: the value goes under the label, as in iOS Settings, instead of
        // squeezing both into one line.
        let layout = variant == .native && dynamicTypeSize.isAccessibilitySize ? .vertical : self.layout
        switch layout {
        case .vertical:
            if variant == .native {
                // As a Contacts field row: label above value, Apple's spacing and row height.
                VStack(alignment: alignment, spacing: NativeMetrics.fieldLabelSpacing) {
                    configuration.label
                    configuration.content
                }
                .padding(.vertical, NativeMetrics.fieldExtraVerticalPadding)
            } else {
                VStack(alignment: alignment, spacing: .xxSmall) {
                    configuration.label
                    configuration.content
                }
            }
        case .horizontal:
            if variant == .native {
                // Native values colour themselves (secondary text, blue links).
                HStack {
                    configuration.label
                    Spacer()
                    configuration.content
                }
            } else {
                HStack {
                    configuration.label
                    Spacer()
                    configuration.content
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

// MARK: - Inits
extension KeyValue {

    /// Creates Zuper KeyValue component.
    public init(
        _ key: String = "",
        value: String = "",
        size: Size = .normal,
        layout: Layout = .vertical,
        alignment: HorizontalAlignment = .leading
    ) {
        self.key = key
        self.value = value
        self.customValue = nil
        self.size = size
        self.layout = layout
        self.alignment = alignment
    }

    /// Creates Zuper KeyValue component whose value is any view (a link, a button, a lookup…).
    ///
    /// The value gets the same font and colour as a text value of the same variant; `SwiftUI.Text`
    /// inside inherits them.
    public init<Value: View>(
        _ key: String,
        size: Size = .normal,
        layout: Layout = .vertical,
        alignment: HorizontalAlignment = .leading,
        @ViewBuilder value: () -> Value
    ) {
        self.key = key
        self.value = ""
        self.customValue = AnyView(value())
        self.size = size
        self.layout = layout
        self.alignment = alignment
    }
}

// MARK: - Types
extension KeyValue {

    /// Layout direction for key-value pair.
    public enum Layout {
        /// Key on top, value below (default).
        case vertical
        /// Key on leading side, value on trailing side (native LabeledContent style).
        case horizontal
    }

    public enum Size {
        case normal
        case large

        var keySize: TextSize {
            switch self {
                case .normal:   return .caption
                case .large:    return .subheadline
            }
        }

        var valueSize: TextSize {
            switch self {
                case .normal:   return .subheadline  // 16pt - Apple HIG secondary content
                case .large:    return .callout     // 17pt - Apple HIG primary content
            }
        }

        /// Native label: `.subheadline` above the value (Contacts), `.body` beside it (Settings row).
        func nativeKeySize(_ layout: Layout) -> TextSize {
            switch (self, layout) {
            case (.normal, .vertical):      return .subheadline
            case (.large, .vertical):       return .body
            case (_, .horizontal):          return .body
            }
        }

        /// Native value: `.body`, or `.title3` for `.large`.
        var nativeValueSize: TextSize {
            self == .normal ? .body : .title3
        }
    }
}

// MARK: - Previews
struct KeyValuePreviews: PreviewProvider {

    static let key = "Key"
    static let value = "Value"
    static let longValue = "Some very very very very very long value"

    static var previews: some View {
        PreviewWrapper {
            standalone
            storybook
        }
        .padding(.medium)
        .previewLayout(PreviewLayout.sizeThatFits)
    }

    static var standalone: some View {
        VStack {
            KeyValue(key, value: value)
            KeyValue()          // EmptyView
            KeyValue("")        // EmptyView
            KeyValue(value: "") // EmptyView
        }
    }

    static var storybook: some View {
        VStack(alignment: .leading, spacing: .large) {
            KeyValue("Key", value: value)
            KeyValue("Key", value: value, size: .large)
            Separator()
            KeyValue("Key", value: value, layout: .horizontal)
            KeyValue("Key", value: value, size: .large, layout: .horizontal)
            Separator()
            HStack(alignment: .firstTextBaseline, spacing: .large) {
                KeyValue("Key with no value")
                Spacer()
                KeyValue(value: "Value with no key")
            }
            Separator()
            HStack(alignment: .firstTextBaseline, spacing: .large) {
                KeyValue("Trailing very long key", value: longValue, alignment: .trailing)
                Spacer()
                KeyValue("Centered very long key", value: longValue, alignment: .center)
                Spacer()
                KeyValue("Leading very long key", value: longValue, alignment: .leading)
            }
        }
    }

    static var snapshot: some View {
        storybook
            .padding(.medium)
    }

    /// Cases added in 4.0.0 (IOS-4997): a custom value view in each layout.
    static var additions: some View {
        VStack(alignment: .leading, spacing: .large) {
            KeyValue("Website") {
                SwiftUI.Text("zuper.co").foregroundStyle(.tint)
            }
            KeyValue("Assigned to", layout: .horizontal) {
                SwiftUI.Label("Priya Raman", systemImage: "person.crop.circle")
            }
            KeyValue("Notes", value: longValue)
            KeyValue("Tax exempt", value: "-")
        }
        .padding(.medium)
    }
}

struct KeyValueDynamicTypePreviews: PreviewProvider {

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
        KeyValuePreviews.storybook
    }
}
