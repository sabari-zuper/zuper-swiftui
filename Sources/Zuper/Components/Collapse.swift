import SwiftUI

/// Orbit component that hides long or complex content.
///
/// A ``Collapse`` consists of a header and a collapsible content.
///
/// ```swift
/// Collapse("Details", isExpanded: $showDetails) {
///     content
/// }
/// ```
///
/// Native variant: SwiftUI's `DisclosureGroup` (the iOS disclosure triangle: points right when closed,
/// down when open; VoiceOver reads the expanded state).
///
/// - Note: [Orbit.kiwi documentation](https://orbit.kiwi/components/collapse/)
public struct Collapse<Header: View, Content: View>: View {

    @Environment(\.zuperVariant) private var variant

    private let headerVerticalPadding: CGFloat
    /// The title of a titled Collapse, so the native variant can draw it in the `.body` style.
    private var title: String? = nil
    private let showSeparator: Bool
    private let isExpanded: Binding<Bool>?
    @ViewBuilder private let content: Content
    @ViewBuilder private let header: Header

    public var body: some View {
        if variant == .native {
            nativeBody
        } else {
            zuperBody
        }
    }

    private var nativeBody: some View {
        BindingSource(isExpanded, fallbackInitialValue: false) { $isExpanded in
            // Measured against `DisclosureGroup` in an inset-grouped List (iOS 26 / 27): `.body` title,
            // system row height, child rows indented 20 pt.
            DisclosureGroup(isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: 0) {
                    // The header separator a List draws under an expanded DisclosureGroup.
                    Separator()
                    content
                        .padding(.leading, NativeMetrics.disclosureIndent)
                }
            } label: {
                Group {
                    if let title {
                        Text(title, size: .body, color: .primary)
                    } else {
                        header
                    }
                }
                .accessibility(.collapseHeader)
                // DisclosureGroup's default style adds its own label padding outside a List (measured
                // ~8 pt), so the header asks for that much less to land on the system row height.
                // ponytail: measured offset; re-check with scripts/audit-capture.sh on new iOS versions.
                .padding(.vertical, NativeMetrics.rowVerticalPadding - 4)
                .frame(minHeight: NativeMetrics.rowMinHeight - 8)
            }
            .modifier(ListDisclosureChevron())
            .overlay(separator, alignment: .bottom)
        }
    }

    private var zuperBody: some View {
        BindingSource(isExpanded, fallbackInitialValue: false) { $isExpanded in
            VStack(alignment: .leading, spacing: 0) {
                SwiftUI.Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: 0) {
                        header
                            .accessibility(.collapseHeader)

                        Spacer(minLength: .xSmall)

                        Icon(content: .chevronDown)
                            .rotationEffect(isExpanded ? .degrees(180) : .zero)
                    }
                    .padding(.vertical, headerVerticalPadding)
                }
                .buttonStyle(ListChoiceButtonStyle())

                if isExpanded {
                    content
                        .padding(.vertical, .small)
                }
            }
            .overlay(separator, alignment: .bottom)
        }
    }

    @ViewBuilder private var separator: some View {
        if showSeparator {
            Separator()
        }
    }
}

// MARK: - Inits

public extension Collapse {

    /// Creates Orbit ``Collapse`` component with a binding to the expansion state.
    init(
        isExpanded: Binding<Bool>,
        showSeparator: Bool = true,
        @ViewBuilder content: () -> Content,
        @ViewBuilder header: () -> Header
    ) {
        self.header = header()
        self.headerVerticalPadding = 0
        self.content = content()
        self.showSeparator = showSeparator
        self.isExpanded = isExpanded
    }

    /// Creates Orbit ``Collapse`` component.
    init(@ViewBuilder content: () -> Content, showSeparator: Bool = true, @ViewBuilder header: () -> Header) {
        self.header = header()
        self.headerVerticalPadding = 0
        self.content = content()
        self.showSeparator = showSeparator
        self.isExpanded = nil
    }
}

public extension Collapse where Header == Text {

    /// Creates Orbit ``Collapse`` component with a binding to the expansion state.
    init(_ title: String, isExpanded: Binding<Bool>, showSeparator: Bool = true,  @ViewBuilder content: () -> Content) {
        self.header = Text(title)
        self.headerVerticalPadding = .small
        self.title = title
        self.content = content()
        self.showSeparator = showSeparator
        self.isExpanded = isExpanded
    }

    /// Creates Orbit ``Collapse`` component.
    init(_ title: String, showSeparator: Bool = true, @ViewBuilder content: () -> Content) {
        self.header = Text(title)
        self.headerVerticalPadding = .small
        self.title = title
        self.content = content()
        self.showSeparator = showSeparator
        self.isExpanded = nil
    }
}

// MARK: - Previews
struct CollapsePreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            collapsed
            expanded
            snapshot
        }
        .previewLayout(.sizeThatFits)
    }

    static func previewContent(isExpanded: Bool) -> some View {
        VStack(spacing: 0) {
            StateWrapper(initialState: isExpanded) { isExpanded in
                Collapse("Toggle custom content", isExpanded: isExpanded) {
                    contentPlaceholder
                }
            }
            StateWrapper(initialState: isExpanded) { isExpanded in
                Collapse(
                    "Toggle text content with absurdly long description that wraps to another line",
                    isExpanded: isExpanded
                ) {
                    contentPlaceholder
                }
            }
            StateWrapper(initialState: isExpanded) { isExpanded in
//                Collapse(isExpanded: isExpanded) {
//                    contentPlaceholder
//                } header: {
//                    headerPlaceholder
//                }
                Collapse {
                    contentPlaceholder
                } header: {
                    Text("Zuper", size: .custom(25), color: .inkDark)
                }

            }
        }
        .padding(.medium)
    }

    static var collapsed: some View {
        previewContent(isExpanded: false)
    }

    static var expanded: some View {
        previewContent(isExpanded: true)
    }

    static var snapshot: some View {
        VStack(spacing: 0) {
            Collapse("Toggle content (collapsed)") {
                contentPlaceholder
            }
            Collapse("Toggle content (expanded)", isExpanded: .constant(true)) {
                contentPlaceholder
            }
            Collapse {
                contentPlaceholder
            } header: {
                headerPlaceholder
            }
            Collapse("No separator", showSeparator: false) {
                contentPlaceholder
            }
        }
        .padding(.medium)
    }
}

extension Collapse {
    
    // Button style wrapper for ListChoice.
    // Solves the touch-down, touch-up animations that would otherwise need gesture avoidance logic.
    struct ListChoiceButtonStyle: SwiftUI.ButtonStyle {

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .background(
                    backgroundColor(isPressed: configuration.isPressed)
                        .contentShape(Rectangle())
                )
        }

        func backgroundColor(isPressed: Bool) -> Color {
            isPressed ? .inkNormal.opacity(0.06) : .clear
        }
    }
}

/// Before iOS 26 a `DisclosureGroup` outside a `List` draws a dimmed chevron; inside a List it is the solid tint
/// colour. Native Collapse lives in cards, so on iOS 17 it draws the List chevron (review 10/33). iOS 26+ is the
/// system style unchanged.
private struct ListDisclosureChevron: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
        } else {
            content.disclosureGroupStyle(ListChevronDisclosureStyle())
        }
    }
}

private struct ListChevronDisclosureStyle: DisclosureGroupStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SwiftUI.Button {
                withAnimation { configuration.isExpanded.toggle() }
            } label: {
                HStack {
                    configuration.label
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.body.weight(.semibold))
                        .imageScale(.small)
                        .foregroundStyle(.tint)
                        .rotationEffect(.degrees(configuration.isExpanded ? 90 : 0))
                }
                // Measured against DisclosureGroup in a List on iOS 17.5: header 44 pt.
                .padding(.vertical, 2.7)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isButton)
            .accessibilityValue(configuration.isExpanded ? "Expanded" : "Collapsed")
            if configuration.isExpanded {
                configuration.content
            }
        }
    }
}
