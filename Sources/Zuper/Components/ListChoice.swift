import SwiftUI

public enum ListChoiceDisclosurePosition {
    case leading
    case trailing
}

public enum ListChoiceDisclosure: Equatable {
    
    public enum ButtonType {
        case add
        case remove
    }
    
    case none
    /// An iOS-style disclosure indicator.
    case disclosure(Color = .inkNormal)
    /// A non-interactive button.
    case button(type: ButtonType)
    /// A non-interactive ButtonLink.
    case buttonLink(String, style: ButtonLink.ColorStyle = .primary)
    /// A non-interactive checkbox.
    case checkbox(isChecked: Bool = true, state: Checkbox.State = .normal)
    /// A non-interactive radio.
    case radio(isChecked: Bool = true, state: Radio.State = .normal)
    /// A non-interactive radio.
    case `switch`(isEnabled: Bool = true, isOn: Bool = true)
    /// An icon content.
    case icon(Icon.Content)
    /// A non-interactive selection circle for picking several items from a list (Mail's edit mode, Photos).
    ///
    /// Default look: a 22 pt `blueNormal` circle with a white bold tick, and a 1.5 pt `cloudDark` ring when not
    /// checked; the tick scales in with the fill. Native: Apple's selection indicator (`checkmark.circle.fill` in
    /// system blue, `circle` when not checked), as ``Checkbox`` draws it in that look.
    case circleCheck(isChecked: Bool = true)
}

/// The horizontal insets a ``ListChoice`` adds around its header and its disclosure.
public enum ListChoiceHeaderInsets: Equatable {
    /// The row insets: the header content is inset from the row's edge when the row has no title or icon, and from
    /// the trailing edge when it has no disclosure; the disclosure is inset on both sides.
    case `default`
    /// No row insets: the header content and the disclosure sit flush with the row's edges, and the caller's
    /// content owns its spacing (a custom row such as an avatar, a name and a selection circle).
    case none
}
/// Size options for ListChoice icon background.
public enum ListChoiceIconBackgroundSize {
    /// Default size (30x30pt)
    case `default`
    /// Custom size
    case custom(CGFloat)

    var value: CGFloat {
        switch self {
        case .default:
            return 30
        case .custom(let size):
            return size
        }
    }
}


/// Shows one of a selectable list of items with similar structures.
///
/// Native variant: an iOS `List` row. `.body` title (default size), the system disclosure indicator
/// (`chevron.right`, footnote semibold, tertiary), Settings-style icon tiles (solid colour, white glyph),
/// at least 44 pt tall, system press highlight and no forced haptic.
///
/// - Important: Component expands horizontally unless prevented by `fixedSize` or `idealSize` modifier.
public struct ListChoice<HeaderContent: View, Content: View>: View {

    public let verticalPadding: CGFloat = .small + 1/3   // Results in ±45 height at normal text size

    @ScaledMetric(relativeTo: .body) private var scaledRowPadding = NativeMetrics.rowVerticalPadding
    @Environment(\.idealSize) var idealSize
    @Environment(\.zuperVariant) private var variant

    private var isNative: Bool { variant == .native }

    let title: String
    let description: String
    let iconContent: Icon.Content
    let iconBackgroundColor: Color?
    let iconBackgroundSize: ListChoiceIconBackgroundSize
    let iconSize: Icon.Size
    let value: String
    let titleSize: TextSize
    let titleWeight: Font.Weight
    let titleColor: TextColor?
    let disclosure: ListChoiceDisclosure
    let showSeparator: Bool
    let showsPressHighlight: Bool
    let content: Content
    let action: () -> Void
    let position: ListChoiceDisclosurePosition
    let headerInsets: ListChoiceHeaderInsets
    @ViewBuilder let headerContent: HeaderContent

    public var body: some View {
        if isEmpty == false {
            SwiftUI.Button(
                action: {
                    if !isNative { HapticsProvider.sendHapticFeedback(.light(0.5)) }
                    action()
                },
                label: {
                    buttonContent
                }
            )
            .buttonStyle(ListChoiceButtonStyle(showsPressHighlight: showsPressHighlight, isNative: isNative))
            .accessibilityElement(children: .ignore)
            .accessibility(label: .init(title))
            .accessibility(value: .init(value))
            .accessibility(hint: .init(description))
            .accessibility(addTraits: .isButton)
            .accessibility(addTraits: accessibilityTraitsToAdd)
        }
    }

    @ViewBuilder var buttonContent: some View {
        HStack(spacing: 0) {
            // If position is leading
            if position == .leading {
                disclosureView
                    .padding(.leading, hasRowInsets ? rowInset : 0)
                    .padding(.vertical, isNative ? 0 : .small)
                    .modifier(RowAccessory(isNative: isNative))
            }
            VStack(alignment: .leading, spacing: 0) {
                header
                content
            }
            // If position is trailing
            if position == .trailing {
                disclosureView
                    .padding(.horizontal, hasRowInsets ? rowInset : 0)
                    .padding(.vertical, isNative ? 0 : .small)
                    .modifier(RowAccessory(isNative: isNative))
            }
        }
        .frame(maxWidth: idealSize.horizontal == true ? nil : .infinity, alignment: .leading)
        .frame(minHeight: isNative ? NativeMetrics.rowMinHeight : nil)
        .overlay(separator, alignment: .bottom)
    }
    
    @ViewBuilder var header: some View {
        if isHeaderEmpty == false || isCustomHeaderEmpty == false {
            HStack(spacing: 0) {
                headerTexts
                    .padding(.trailing, .xSmall)

                if isHeaderEmpty == false, idealSize.horizontal == nil {
                    Spacer(minLength: 0)
                }

                TextStrut(.callout)
                    .padding(.vertical, rowVerticalPadding)

                headerContent
                    .padding(.leading, isHeaderEmpty && hasRowInsets ? rowInset : 0)
                    .padding(.trailing, disclosure == .none && hasRowInsets ? rowInset : 0)
                    .accessibility(.listChoiceValue)
            }
        }
    }
    
    @ViewBuilder var headerTexts: some View {
        if isHeaderEmpty == false {
            HStack(alignment: .center, spacing: nativeTileColumn == nil ? .xSmall : Self.nativeTileSpacing) {
                iconView
                    // Reserve an icon column so SF Symbols of differing widths don't shift where the
                    // title starts (restores e2041be, lost in 0b0f2b2). `minWidth`, not `width`: an icon
                    // larger than the column (accessibility text sizes) widens its own row instead of
                    // overlapping the title. Icon-less rows keep their natural layout.
                    .frame(minWidth: iconContent.isEmpty || nativeTileColumn != nil ? nil : iconBackgroundSize.value, alignment: .center)
                    // Native tile: centred in Apple's Label icon column, which is narrower than the tile.
                    .frame(width: nativeTileColumn)
                    .modifier(LegacyIconRow(isNative: isNative))
                    .accessibility(.listChoiceIcon)
                
                if isHeaderTextEmpty == false {
                    VStack(alignment: .labelTextLeading, spacing: .xxxSmall) {
                        Text(title, size: resolvedTitleSize, color: titleColor, weight: resolvedTitleWeight)
                            .accessibility(.listChoiceTitle)
                        // Native: Apple's secondary line in a List row is .subheadline (review 11/33).
                        Text(description, size: isNative ? .subheadline : .footnote, color: .inkNormal)
                            .accessibility(.listChoiceDescription)
                    }
                }
            }
            .padding(.leading, rowInset)
            .padding(.vertical, rowVerticalPadding)
            // Apple gives a two-line row (title + secondary line) more margin (measured, review 11/33).
            .padding(.vertical, isNative && description.isEmpty == false ? NativeMetrics.subtitleRowExtraPadding : 0)
        }
    }

    /// Native icon tile (Settings style) as a `Label` in a List row draws it: centred in an icon column 6 pt narrower
    /// than the tile (2 pt on iOS 17), text 16 pt after the column. A 30 pt tile starts 3 pt inside the row inset and
    /// the text 40 pt after it (44 on 17), measured on 27.2 / 26.5 / 17.5 (review 27/33).
    private var nativeTileColumn: CGFloat? {
        guard isNative, iconBackgroundColor != nil, iconContent.isEmpty == false else { return nil }
        if #available(iOS 26, *) { return iconBackgroundSize.value - 6 }
        return iconBackgroundSize.value - 2
    }
    private static var nativeTileSpacing: CGFloat { 16 }

    /// Row insets: the measured system list-row metrics in `.native` (``NativeMetrics``), Zuper's otherwise.
    private var rowInset: CGFloat { isNative ? NativeMetrics.rowInset : .medium }
    /// `false` for ``ListChoiceHeaderInsets/none``: the header content and the disclosure sit flush with the row.
    private var hasRowInsets: Bool { headerInsets == .default }
    private var rowVerticalPadding: CGFloat {
        isNative ? NativeMetrics.rowVerticalPadding(scaled: scaledRowPadding) : verticalPadding
    }

    /// Native: a list row title is `.body` regular; explicit sizes and weights (e.g. a `.headline`
    /// card title) are kept.
    private var resolvedTitleSize: TextSize {
        if isNative, case .subheadline = titleSize { return .body }
        return titleSize
    }

    private var resolvedTitleWeight: Font.Weight {
        isNative && titleWeight == .medium ? .regular : titleWeight
    }

    @ViewBuilder var iconView: some View {
        if isNative, let iconBackgroundColor {
            // Settings-style tile: solid colour, white glyph. The SF Symbol fits inside 66 % of the tile, as Apple's
            // Settings icons do (19–21 pt in a 29 pt tile, measured on 26.5); at text size wide symbols such as
            // `checklist` or `ruler` touched the edges (F41, audit DS-7).
            Group {
                if case let .sfSymbol(name, _, weight) = iconContent {
                    Image(systemName: name)
                        .resizable()
                        .fontWeight(weight)
                        .scaledToFit()
                        .frame(width: iconBackgroundSize.value * 0.66, height: iconBackgroundSize.value * 0.66)
                } else {
                    Icon(content: iconContent, size: .custom(iconBackgroundSize.value / 1.5))
                }
            }
                .foregroundColor(.white)
                .frame(width: iconBackgroundSize.value, height: iconBackgroundSize.value)
                .background(
                    RoundedRectangle(cornerRadius: iconBackgroundSize.value * 0.25, style: .continuous)
                        .fill(iconBackgroundColor)
                )
        } else if let iconBackgroundColor {
            Icon(content: iconContent, size: .custom(iconBackgroundSize.value/1.5))
                .foregroundColor(iconBackgroundColor)
                .frame(width: iconBackgroundSize.value, height: iconBackgroundSize.value)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(iconBackgroundColor.opacity(0.2))
                )
        } else {
            Icon(content: iconContent, size: iconSize)
                .foregroundColor(.inkDark)
        }
    }

    @ViewBuilder var disclosureView: some View {
        switch disclosure {
            case .none:
                EmptyView()
            case .disclosure(let color):
                if isNative {
                    // The system disclosure indicator; 2 pt in from the row inset, where the system draws
                    // it (audit, iOS 26 / 27).
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .padding(.trailing, 2)
                        .accessibilityHidden(true)
                } else {
                    icon("chevron.right", color: color)
                    .padding(.leading, -.xSmall)
                }
            case .button(let type):
                disclosureButton(type: type)
            case .buttonLink(let label, let style):
                ButtonLink(label, colorStyle: style)
            case .checkbox(let isChecked, let state):
                if isNative {
                    nativeCheckmark(isChecked)
                } else {
                    Checkbox(state: state, isChecked: isChecked)
                }
            case .radio(let isChecked, let state):
                if isNative {
                    nativeCheckmark(isChecked)
                } else {
                    Radio(state: state, isChecked: isChecked)
                }
            case .icon(let content):
                Icon(content: content)
            case .circleCheck(let isChecked):
                if isNative {
                    nativeCircleCheck(isChecked)
                } else {
                    circleCheck(isChecked)
                }
        case .switch(isEnabled: let isEnabled, isOn: let isOn):
            Switch(isOn: .constant(isOn), isEnabled: isEnabled)
        }
    }
    
    /// Apple's option-list checkmark (inline Picker, Clock › Repeat): a plain checkmark on chosen rows, nothing on
    /// the others, for pick-one (.radio) and pick-several (.checkbox) alike; system blue whatever the app tint
    /// (review 11/33, decision N6).
    private func nativeCheckmark(_ isChecked: Bool) -> some View {
        Image(systemName: "checkmark")
            .font(.body.weight(.semibold))
            .foregroundStyle(Color(uiColor: .systemBlue))
            .padding(.trailing, 2.3)
            .opacity(isChecked ? 1 : 0)
            .accessibilityHidden(true)
    }

    /// The default look's selection circle (IOS-4880): a circle, not the square ``Checkbox``, because iOS marks
    /// multi-select in a list with a circle and keeps squares for forms. The tick is the SF Symbol `checkmark`, the
    /// glyph iOS uses for a selected row, and scales in with the fill.
    private func circleCheck(_ isChecked: Bool) -> some View {
        Circle()
            .fill(isChecked ? Color.blueNormal : Color.clear)
            .frame(width: 22, height: 22)
            .overlay {
                Circle()
                    .strokeBorder(isChecked ? Color.blueNormal : Color.cloudDark, lineWidth: 1.5)
            }
            .overlay {
                if isChecked {
                    Icon(content: .sfSymbol("checkmark", color: .whiteNormal, weight: .bold), size: .compact)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.18), value: isChecked)
            .accessibilityHidden(true)
    }

    /// Apple's selection indicator (Mail, Photos, Reminders), as the native ``Checkbox`` draws it: a blue tick in a
    /// filled circle when checked, an empty circle when not; system blue whatever the app tint.
    private func nativeCircleCheck(_ isChecked: Bool) -> some View {
        Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
            // Apple's List selection circle is 21 pt (measured on iOS 27.2): the .title2 symbol.
            .font(.title2)
            .foregroundStyle(isChecked ? AnyShapeStyle(Color(uiColor: .systemBlue)) : AnyShapeStyle(.tertiary))
            .accessibilityHidden(true)
    }

    @ViewBuilder func disclosureButton(type: ListChoiceDisclosure.ButtonType) -> some View {
        switch type {
            case .add:      Button(icon("plus", color: nil).content, style: .secondary, size: .small).fixedSize()
        case .remove:   Button(icon("minus", color: nil).content, style: .secondary, size: .small).fixedSize()
        }
    }

    @ViewBuilder var separator: some View {
        if showSeparator {
            Separator()
                .padding(.leading, separatorLeadingPadding)
                .padding(.trailing, separatorTrailingPadding)
        }
    }

    var separatorLeadingPadding: CGFloat {
        if isHeaderEmpty {
            // When there's custom content but no header, add medium padding
            if !isCustomContentEmpty || !isCustomHeaderEmpty {
                return rowInset
            }
            return 0
        }

        if iconContent.isEmpty {
            return rowInset
        }

        if let nativeTileColumn { return rowInset + nativeTileColumn + Self.nativeTileSpacing }

        // Separator starts where the title starts: leading padding + icon column + spacing. Same for
        // icons with and without a background, now that both use the fixed column.
        return rowInset + iconBackgroundSize.value + .xSmall
    }
    
    var separatorTrailingPadding: CGFloat {
        // Native: Apple's row separator (short of the trailing edge on iOS 26+, to the edge on 17).
        if isNative { return NativeMetrics.rowSeparatorInsets.trailing }
        // Add trailing padding when there's a disclosure view
        if disclosure != .none {
            return rowInset
        }
        return 0
    }

    var isEmpty: Bool {
        isHeaderEmpty && isCustomHeaderEmpty && isCustomContentEmpty && disclosure == .none
    }
    
    var isHeaderEmpty: Bool {
        iconContent.isEmpty && isHeaderTextEmpty
    }

    var isCustomHeaderEmpty: Bool {
        headerContent is EmptyView
    }

    var isCustomContentEmpty: Bool {
        content is EmptyView
    }

    var isHeaderTextEmpty: Bool {
        title.isEmpty && description.isEmpty
    }
    
    var accessibilityTraitsToAdd: AccessibilityTraits {
        switch disclosure {
        case .none, .disclosure, .button(.add), .buttonLink, .checkbox(false, _), .radio(false, _), .icon,
             .circleCheck(false):
            return []
        case .button(.remove), .checkbox(true, _), .radio(true, _), .circleCheck(true):
            return .isSelected
        case .switch(isEnabled: _, isOn: _):
            return []
        }
    }

    private init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        iconBackgroundColor: Color? = nil,
        iconBackgroundSize: ListChoiceIconBackgroundSize = .default,
        iconSize: Icon.Size = .default,
        value: String = "",
        titleSize: TextSize = .subheadline,
        titleWeight: Font.Weight = .medium,
        titleColor: TextColor? = .inkDark,
        disclosure: ListChoiceDisclosure = .disclosure(),
        showSeparator: Bool = true,
        showsPressHighlight: Bool = true,
        disclosurePosition: ListChoiceDisclosurePosition = .trailing,
        headerInsets: ListChoiceHeaderInsets = .default,
        action: @escaping () -> Void = {},
        @ViewBuilder content: () -> Content,
        @ViewBuilder headerContent: () -> HeaderContent
    ) {
        self.title = title
        self.description = description
        self.value = value
        self.titleSize = titleSize
        self.titleWeight = titleWeight
        self.titleColor = titleColor
        self.iconContent = icon
        self.iconBackgroundColor = iconBackgroundColor
        self.iconBackgroundSize = iconBackgroundSize
        self.iconSize = iconSize
        self.disclosure = disclosure
        self.showSeparator = showSeparator
        self.showsPressHighlight = showsPressHighlight
        self.action = action
        self.content = content()
        self.headerContent = headerContent()
        self.position = disclosurePosition
        self.headerInsets = headerInsets
    }
}

// MARK: - Inits
public extension ListChoice {
    
    /// Creates Zuper ListChoice component with optional content and vertically centered header content.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        iconBackgroundColor: Color? = nil,
        iconBackgroundSize: ListChoiceIconBackgroundSize = .default,
        iconSize: Icon.Size = .default,
        titleSize: TextSize = .subheadline,
        disclosure: ListChoiceDisclosure = .disclosure(),
        showSeparator: Bool = true,
        showsPressHighlight: Bool = true,
        disclosurePosition: ListChoiceDisclosurePosition = .trailing,
        headerInsets: ListChoiceHeaderInsets = .default,
        action: @escaping () -> Void = {},
        @ViewBuilder content: () -> Content,
        @ViewBuilder headerContent: () -> HeaderContent
    ) {
        self.init(
            title,
            description: description,
            icon: icon,
            iconBackgroundColor: iconBackgroundColor,
            iconBackgroundSize: iconBackgroundSize,
            iconSize: iconSize,
            value: "",
            titleSize: titleSize,
            disclosure: disclosure,
            showSeparator: showSeparator,
            showsPressHighlight: showsPressHighlight,
            disclosurePosition: disclosurePosition,
            headerInsets: headerInsets,
            action: action,
            content: content,
            headerContent: headerContent
        )
    }

    /// Creates Zuper ListChoice component with optional vertically centered header content.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        iconBackgroundColor: Color? = nil,
        iconBackgroundSize: ListChoiceIconBackgroundSize = .default,
        iconSize: Icon.Size = .default,
        titleSize: TextSize = .subheadline,
        disclosure: ListChoiceDisclosure = .disclosure(),
        showSeparator: Bool = true,
        showsPressHighlight: Bool = true,
        disclosurePosition: ListChoiceDisclosurePosition = .trailing,
        headerInsets: ListChoiceHeaderInsets = .default,
        action: @escaping () -> Void = {},
        @ViewBuilder headerContent: () -> HeaderContent
    ) where Content == EmptyView {
        self.init(
            title,
            description: description,
            icon: icon,
            iconBackgroundColor: iconBackgroundColor,
            iconBackgroundSize: iconBackgroundSize,
            iconSize: iconSize,
            titleSize: titleSize,
            disclosure: disclosure,
            showSeparator: showSeparator,
            showsPressHighlight: showsPressHighlight,
            disclosurePosition: disclosurePosition,
            headerInsets: headerInsets,
            action: action,
            content: { EmptyView() },
            headerContent: headerContent
        )
    }

    /// Creates Zuper ListChoice component with optional content.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        iconBackgroundColor: Color? = nil,
        iconBackgroundSize: ListChoiceIconBackgroundSize = .default,
        iconSize: Icon.Size = .default,
        titleSize: TextSize = .subheadline,
        disclosure: ListChoiceDisclosure = .disclosure(),
        showSeparator: Bool = true,
        showsPressHighlight: Bool = true,
        disclosurePosition: ListChoiceDisclosurePosition = .trailing,
        headerInsets: ListChoiceHeaderInsets = .default,
        action: @escaping () -> Void = {},
        @ViewBuilder content: () -> Content
    ) where HeaderContent == EmptyView {
        self.init(
            title,
            description: description,
            icon: icon,
            iconBackgroundColor: iconBackgroundColor,
            iconBackgroundSize: iconBackgroundSize,
            iconSize: iconSize,
            titleSize: titleSize,
            disclosure: disclosure,
            showSeparator: showSeparator,
            showsPressHighlight: showsPressHighlight,
            disclosurePosition: disclosurePosition,
            headerInsets: headerInsets,
            action: action,
            content: content,
            headerContent: { EmptyView() }
        )
    }

    /// Creates Zuper ListChoice component.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        iconBackgroundColor: Color? = nil,
        iconBackgroundSize: ListChoiceIconBackgroundSize = .default,
        iconSize: Icon.Size = .default,
        titleSize: TextSize = .subheadline,
        titleWeight: Font.Weight = .medium,
        titleColor: TextColor? = .inkDark,
        disclosure: ListChoiceDisclosure = .disclosure(),
        showSeparator: Bool = true,
        showsPressHighlight: Bool = true,
        disclosurePosition: ListChoiceDisclosurePosition = .trailing,
        headerInsets: ListChoiceHeaderInsets = .default,
        action: @escaping () -> Void = {}
    ) where HeaderContent == EmptyView, Content == EmptyView {
        self.init(
            title,
            description: description,
            icon: icon,
            iconBackgroundColor: iconBackgroundColor,
            iconBackgroundSize: iconBackgroundSize,
            iconSize: iconSize,
            titleSize: titleSize,
            titleWeight: titleWeight,
            titleColor: titleColor,
            disclosure: disclosure,
            showSeparator: showSeparator,
            showsPressHighlight: showsPressHighlight,
            disclosurePosition: disclosurePosition,
            headerInsets: headerInsets,
            action: action,
            content: { EmptyView() },
            headerContent: { EmptyView() }
        )
    }
}

public extension ListChoice where HeaderContent == Text {

    /// Creates Zuper ListChoice component with text based header value and optional custom content.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        iconBackgroundColor: Color? = nil,
        iconBackgroundSize: ListChoiceIconBackgroundSize = .default,
        iconSize: Icon.Size = .default,
        value: String,
        titleSize: TextSize = .subheadline,
        disclosure: ListChoiceDisclosure = .disclosure(),
        showSeparator: Bool = true,
        showsPressHighlight: Bool = true,
        disclosurePosition: ListChoiceDisclosurePosition = .trailing,
        headerInsets: ListChoiceHeaderInsets = .default,
        action: @escaping () -> Void = {},
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title,
            description: description,
            icon: icon,
            iconBackgroundColor: iconBackgroundColor,
            iconBackgroundSize: iconBackgroundSize,
            iconSize: iconSize,
            value: value,
            titleSize: titleSize,
            disclosure: disclosure,
            showSeparator: showSeparator,
            showsPressHighlight: showsPressHighlight,
            disclosurePosition: disclosurePosition,
            headerInsets: headerInsets,
            action: action,
            content: content
        ) {
            Text(value, weight: .medium)
        }
    }

    /// Creates Zuper ListChoice component with text based header value.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        iconBackgroundColor: Color? = nil,
        iconBackgroundSize: ListChoiceIconBackgroundSize = .default,
        iconSize: Icon.Size = .default,
        value: String,
        titleSize: TextSize = .subheadline,
        disclosure: ListChoiceDisclosure = .disclosure(),
        showSeparator: Bool = true,
        showsPressHighlight: Bool = true,
        disclosurePosition: ListChoiceDisclosurePosition = .trailing,
        headerInsets: ListChoiceHeaderInsets = .default,
        action: @escaping () -> Void = {}
    ) where Content == EmptyView {
        self.init(
            title,
            description: description,
            icon: icon,
            iconBackgroundColor: iconBackgroundColor,
            iconBackgroundSize: iconBackgroundSize,
            iconSize: iconSize,
            value: value,
            titleSize: titleSize,
            disclosure: disclosure,
            showSeparator: showSeparator,
            showsPressHighlight: showsPressHighlight,
            disclosurePosition: disclosurePosition,
            headerInsets: headerInsets,
            action: action,
            content: { EmptyView() }
        )
    }
}

extension ListChoice {
    
    // Button style wrapper for ListChoice.
    // Solves the touch-down, touch-up animations that would otherwise need gesture avoidance logic.
    struct ListChoiceButtonStyle: SwiftUI.ButtonStyle {

        let showsPressHighlight: Bool
        var isNative = false

        init(showsPressHighlight: Bool = true, isNative: Bool = false) {
            self.showsPressHighlight = showsPressHighlight
            self.isNative = isNative
        }

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .background(
                    backgroundColor(isPressed: configuration.isPressed)
                        .contentShape(Rectangle())
                )
        }

        func backgroundColor(isPressed: Bool) -> Color {
            guard isPressed && showsPressHighlight else { return .clear }
            // Native: a system grey like a selected List row (exact shade unverified).
            return isNative ? Color(uiColor: .systemGray4) : .inkNormal.opacity(0.06)
        }
    }
}

// MARK: - Previews
struct ListChoicePreviews: PreviewProvider {

    static let title = "ListChoice tile"
    static let description = "Further description"
    static let value = "Value"
    static let badge = Badge("3", style: .status(.info, inverted: false))
    static let addButton = ListChoiceDisclosure.button(type: .add)
    static let removeButton = ListChoiceDisclosure.button(type: .remove)
    static let uncheckedCheckbox = ListChoiceDisclosure.checkbox(isChecked: false)
    static let checkedCheckbox = ListChoiceDisclosure.checkbox(isChecked: true)

    static var previews: some View {
        PreviewWrapper {
            zuper
            standalone
            intrinsic
            sizing
            plain
            radio
            storybook
            storybookButton
            storybookCheckbox
        }
        .previewLayout(.sizeThatFits)
    }

    static var zuper: some View {
        VStack(spacing: 0) {
            ListChoice(
                "Zuper with Selection",
                icon: .sfSymbol("checkmark.circle.fill", color: .blueNormal),
                iconSize: .comfortable,
                disclosure: .none,
                showSeparator: false,
            )
            ListChoice(
                "Zuper without Selection",
                icon: .sfSymbol("circle", color: .gray),
                iconSize: .comfortable,
                disclosure: .none,
                showSeparator: false
            )
            ListChoice(headerContent: {
                Text("Zuper Soft solutions")
            })
            ListChoice("Zuper Switch", disclosure: .disclosure(), showSeparator: true, showsPressHighlight: false)
            ListChoice("Zuper Switch", description: "Zuper switch description", icon: gridIcon, disclosure: .radio(), showSeparator: true)
            ListChoice("Tasks", description: "3 Pending Tasks", icon: .sfSymbol("checklist", color: nil), iconBackgroundColor: .blueNormal)
            ListChoice("Settings", description: "App preferences", icon: .sfSymbol("gearshape.fill", color: nil), iconBackgroundColor: .greenNormal)
            ListChoice("Settings", description: "App preferences", icon: .sfSymbol("building.fill", color: nil), iconBackgroundColor: .greenNormal, iconBackgroundSize: .custom(50))
            
        }
    }
    
    
    static var standalone: some View {
        VStack(spacing: 0) {
            ListChoice(title, description: description, icon: gridIcon) {
                contentPlaceholder
            } headerContent: {
                headerContent
            }
            ListChoice(
                "Tasks",
                description: "3 Pending Tasks",
                titleSize: .body,
                disclosure: .disclosure(), headerContent: {
                    // Leading icon with rounded background
                    Image(systemName: "list.bullet")
                        .foregroundColor(.red)
                        .padding(10)
                        .background(Color.red.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                })
            // Empty
            ListChoice(disclosure: .none)
        }
    }

    static var intrinsic: some View {
        ListChoice(title, description: description, icon: gridIcon) {
            intrinsicContentPlaceholder
        } headerContent: {
            intrinsicContentPlaceholder
        }
        .idealSize()
    }

    static var sizing: some View {
        VStack(spacing: .medium) {
            Group {
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ListChoice("Height \(state.wrappedValue)", description: description, icon: gridIcon, value: value)
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ListChoice("Height \(state.wrappedValue)", icon: gridIcon, value: value)
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ListChoice(description: "Height \(state.wrappedValue)", icon: gridIcon)
                    }
                }
                StateWrapper(initialState: CGFloat(0)) { state in
                    ContentHeightReader(height: state) {
                        ListChoice("Height \(state.wrappedValue)")
                    }
                }
            }
            .border(Color.cloudLight)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Color.whiteNormal)
        .previewDisplayName("Sizing")
    }
    
    static var storybook: some View {
        Card(contentLayout: .fill) {
            ListChoice(title)
            ListChoice(title, value: "10")
            ListChoice(title, description: description)
            ListChoice(title, description: "Multiline\ndescription", value: "USD")
            ListChoice(title, icon: .alertCircle)
            ListChoice(title, icon: .alertCircle, value: value)
            ListChoice(title, description: description, icon: .alertCircle)
            ListChoice(title, description: description, icon: .alertCircle, value: value)
            ListChoice(title, description: description, headerContent: {
                badge
            })
            ListChoice(title, description: description, icon: gridIcon, headerContent: {
                badge
            })
        }
    }
    
    static var storybookButton: some View {
        Card(contentLayout: .fill) {
            ListChoice(title, disclosure: addButton)
            ListChoice(title, disclosure: removeButton)
            ListChoice(title, description: description, disclosure: addButton)
            ListChoice(title, description: description, disclosure: removeButton)
            ListChoice(title, icon: .alertCircle, disclosure: addButton)
            ListChoice(title, icon: .alertCircle, disclosure: removeButton)
            ListChoice(title, description: description, icon: .alertCircle, disclosure: addButton)
            ListChoice(title, description: description, icon: .alertCircle, disclosure: removeButton)
            ListChoice(title, description: description, icon: .alertCircle, value: value, disclosure: addButton)
            ListChoice(title, description: description, icon: .alertCircle, disclosure: removeButton) {
                contentPlaceholder
            } headerContent: {
                headerContent
            }
        }
        .previewDisplayName("Button")
    }

    static var storybookCheckbox: some View {
        Card(contentLayout: .fill) {
            ListChoice(title, disclosure: uncheckedCheckbox)
            ListChoice(title, disclosure: checkedCheckbox)
            ListChoice(title, description: description, disclosure: .checkbox(state: .normal))
            ListChoice(title, description: description, disclosure: .checkbox(state: .disabled))
            ListChoice(title, icon: .alertCircle, disclosure: .checkbox(isChecked: false, state: .normal))
            ListChoice(title, icon: .alertCircle, disclosure: .checkbox(isChecked: false, state: .disabled))
            ListChoice(title, description: description, icon: .alertCircle, disclosure: uncheckedCheckbox)
            ListChoice(title, description: description, icon: .alertCircle, disclosure: checkedCheckbox)
            ListChoice(title, description: description, icon: .alertCircle, value: value, disclosure: uncheckedCheckbox)
            ListChoice(title, description: description, icon: .alertCircle, disclosure: checkedCheckbox) {
                contentPlaceholder
            } headerContent: {
                headerContent
            }
        }
        .previewDisplayName("Checkbox")
    }

    static var radio: some View {
        Card(contentLayout: .fill) {
            ListChoice(title, description: description, disclosure: .radio(isChecked: false))
            ListChoice(title, description: description, disclosure: .radio(isChecked: true))
            ListChoice(title, description: description, disclosure: .radio(state: .normal))
            ListChoice(title, description: description, disclosure: .radio(state: .disabled))
            ListChoice(title, icon: .alertCircle, disclosure: .radio(isChecked: false, state: .normal))
            ListChoice(title, icon: .alertCircle, disclosure: .radio(isChecked: false, state: .disabled))
            ListChoice(
                title,
                description: description,
                icon: .alertCircle,
                disclosure: .radio(isChecked: false),
                action: {}
            ) {
                contentPlaceholder
            } headerContent: {
                headerContent
            }
        }
        .previewDisplayName("Radio")
    }

    static var plain: some View {
        Card(contentLayout: .fill) {
            ListChoice(title, disclosure: .none)
            ListChoice(title, description: description, disclosure: .none)
            ListChoice(title, description: "No Separator", disclosure: .none, showSeparator: false)
            ListChoice(title, icon: .alertCircle, disclosure: .none)
            ListChoice(title, icon: icon("", color: .inkNormal).content, disclosure: .none)
            ListChoice(title, description: description, icon: gridIcon, value: value, disclosure: .none)
            ListChoice(title, description: description, disclosure: .none, headerContent: {
                badge
            })
            ListChoice(title, description: description, disclosure: .checkbox(isChecked: true, state: .normal), showSeparator: true, disclosurePosition: .leading)
            ListChoice(disclosure: .none) {
                contentPlaceholder
            } headerContent: {
                headerContent
            }
            ListChoice(
                title,
                disclosure: .radio(isChecked: true, state: .normal),
                showSeparator: false,
                disclosurePosition: .leading,
                headerContent: { }
            )
        } 
    }

    static var storybookMix: some View {
        VStack(alignment: .leading, spacing: .large) {
            plain
            radio
        }
    }

    static var headerContent: some View {
        Text("Custom\nheader content")
            .padding(.vertical, .medium)
            .frame(maxWidth: .infinity)
            .background(Color.blueLightActive)
    }

    static var snapshot: some View {
        standalone
    }

    /// Settings-style icon tiles (job Overview symbols, widest first) for the snapshot gallery (F41).
    static var tiles: some View {
        VStack(spacing: 0) {
            ListChoice("Tasks", description: "3 pending tasks", icon: .sfSymbol("checklist", color: nil), iconBackgroundColor: .red)
            ListChoice("Measurements", description: "2 items", icon: .sfSymbol("ruler", color: nil), iconBackgroundColor: .pink)
            ListChoice("Line items", description: "4 items", icon: .sfSymbol("list.bullet.rectangle", color: nil), iconBackgroundColor: .blue)
            ListChoice("Appointments", description: "2 appointments", icon: .sfSymbol("calendar.badge.clock", color: nil), iconBackgroundColor: .indigo)
            ListChoice("Internal chat", icon: .sfSymbol("bubble.left.and.bubble.right", color: nil), iconBackgroundColor: .yellow)
            ListChoice("Settings", description: "App preferences", icon: .sfSymbol("gearshape.fill", color: nil), iconBackgroundColor: .greenNormal)
            ListChoice("Large tile", description: "iconBackgroundSize 50", icon: .sfSymbol("building.fill", color: nil), iconBackgroundColor: .greenNormal, iconBackgroundSize: .custom(50), showSeparator: false)
        }
    }

    /// `.circleCheck` and `headerInsets: .none` (IOS-4880): a people picker's rows (avatar, name, selection circle;
    /// a locked person shows a padlock instead), then the same disclosure on a plain titled row.
    static var circleCheck: some View {
        VStack(spacing: 0) {
            personRow("Alex Morgan", isChecked: true)
            personRow("Sam Lee", isChecked: false)
            personRow("Jordan Fitzgerald-Ramirez Montgomery", isChecked: true)
            personRow("Chris Park", isChecked: true, isLocked: true)
            ListChoice("Titled row, checked", disclosure: .circleCheck(isChecked: true))
            ListChoice("Titled row, not checked", disclosure: .circleCheck(isChecked: false), showSeparator: false)
        }
        .padding(.horizontal, .medium)
    }

    /// One person: the header content owns its spacing, so the row adds no insets.
    static func personRow(_ name: String, isChecked: Bool, isLocked: Bool = false) -> some View {
        ListChoice(
            disclosure: isLocked ? .none : .circleCheck(isChecked: isChecked),
            showSeparator: false,
            showsPressHighlight: false,
            headerInsets: .none,
            headerContent: {
                HStack(spacing: .xSmall) {
                    Circle()
                        .fill(Color.cloudLight)
                        .frame(width: 32, height: 32)
                    Text(name, size: .subheadline, color: .custom(.inkDark))
                        .lineLimit(1)
                    Spacer(minLength: .xSmall)
                    if isLocked {
                        Icon(content: .sfSymbol("lock.fill", color: .inkLight, weight: .regular), size: .compact)
                    }
                }
                .padding(.trailing, isLocked ? 0 : .xSmall)
                .padding(.vertical, .xSmall)
                .opacity(isLocked ? 0.6 : 1)
            }
        )
    }
}

struct ListChoiceDynamicTypePreviews: PreviewProvider {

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
        ListChoicePreviews.standalone
        ListChoice(ListChoicePreviews.title, disclosure: ListChoicePreviews.addButton)
        ListChoice(ListChoicePreviews.title, disclosure: ListChoicePreviews.uncheckedCheckbox)
    }
}

/// The row's trailing / leading control is not tappable on its own: the row is. `.zuper` keeps 3.0.13's
/// `.disabled(true)`, which also dims it; native only stops hit testing, so the control is drawn in full colour
/// as in Apple's List rows (review 11/33).
private struct RowAccessory: ViewModifier {
    let isNative: Bool

    func body(content: Content) -> some View {
        if isNative {
            content.allowsHitTesting(false)
        } else {
            content.disabled(true)
        }
    }
}

/// Native iOS 17: the icon tile doesn't add the row margins (see `legacyRowAccessory`).
private struct LegacyIconRow: ViewModifier {
    let isNative: Bool
    func body(content: Content) -> some View {
        if isNative { content.legacyRowAccessory(overflow: 5.7) } else { content }
    }
}
