import SwiftUI

/// Button style wrapper for Tile-like components.
/// Solves the touch-down, touch-up animations that would otherwise need gesture avoidance logic.
public struct TileButtonStyle: SwiftUI.ButtonStyle {


    let style: TileBorderStyle
    let isSelected: Bool
    let status: Status?
    let backgroundColor: Tile.BackgroundColor?

    /// Creates button style wrapper for Tile-like components.
    public init(style: TileBorderStyle = .default, isSelected: Bool = false, status: Status? = nil, backgroundColor: Tile.BackgroundColor? = nil) {
        self.style = style
        self.isSelected = isSelected
        self.status = status
        self.backgroundColor = backgroundColor
    }

    @Environment(\.zuperVariant) private var variant
    @Environment(\.isInsideTileGroup) private var isInsideTileGroup

    public func makeBody(configuration: Configuration) -> some View {
        if variant == .native {
            // Native: a grouped section row; no border or shadow.
            configuration.label
                .background(Color(uiColor: configuration.isPressed ? .systemGray4 : .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: isInsideTileGroup ? 0 : NativeMetrics.sectionCornerRadius,
                                            style: .continuous))
        } else {
            configuration.label
                .background(backgroundColor(isPressed: configuration.isPressed))
                .tileBorder(
                    style,
                    isSelected: isSelected,
                    status: status
                )
        }
    }

    func backgroundColor(isPressed: Bool) -> Color {
        switch (backgroundColor, isPressed) {
            case (let backgroundColor?, true):          return backgroundColor.active
            case (let backgroundColor?, false):         return backgroundColor.normal
            case (.none, true):                         return .whiteNormal
            case (.none, false):                        return .whiteDarker
        }
    }
}

public enum TileDisclosure {
    case none
    /// Icon with optional color override.
    case icon(Icon.Content, alignment: VerticalAlignment = .center)
    /// ButtonLink indicator.
    case buttonLink(_ label: String, style: ButtonLink.ColorStyle = .primary)
}

/// Groups actionable content to make it easy to scan.
///
/// Can be used standalone or wrapped inside a ``TileGroup``.
/// - Important: Component expands horizontally unless prevented by `fixedSize` or `idealSize` modifier.
public struct Tile<Content: View>: View {

    @Environment(\.zuperVariant) private var variant


    @Environment(\.isInsideTileGroup) var isInsideTileGroup
    @Environment(\.isTileSeparatorVisible) var isTileSeparatorVisible
    @Environment(\.idealSize) var idealSize

    public let verticalTextPadding: CGFloat = .medium - 1/6    // Results in ±52 height at normal text size

    let title: String
    let description: String
    let iconContent: Icon.Content
    let disclosure: TileDisclosure
    let showBorder: Bool
    let status: Status?
    let backgroundColor: BackgroundColor?
    let titleStyle: Heading.Style
    let descriptionColor: TextColor
    let action: () -> Void
    @ViewBuilder let content: Content

    public var body: some View {
        SwiftUI.Button(
            action: {
                HapticsProvider.sendHapticFeedback(.light(0.5))
                action()
            },
            label: {
                buttonContent
            }
        )
        .buttonStyle(TileButtonStyle(style: tileBorderStyle, status: status, backgroundColor: backgroundColor))
        .accessibilityElement(children: .ignore)
        .accessibility(label: .init(title))
        .accessibility(hint: .init(description))
        .accessibility(addTraits: .isButton)
    }

    @ViewBuilder var buttonContent: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                header
                content
            }

            if idealSize.horizontal == nil {
                Spacer(minLength: 0)
            }

            disclosureIcon
                .padding(.trailing, .medium)
        }
        .overlay(separator, alignment: .bottom)
    }
    
    @ViewBuilder var header: some View {
        if isHeaderEmpty == false {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Icon(content: iconContent, size: .heading(titleStyle))
                    .foregroundColor(.inkDark)
                    .padding(.trailing, .xSmall)
                    .accessibility(.tileIcon)

                VStack(alignment: .labelTextLeading, spacing: .xxSmall) {
                    Text(title, size: titleStyle.textSize, weight: titleStyle.weight)
                        .accessibilityAddTraits(.isHeader)
                        .accessibility(.tileTitle)
                    Text(description, color: .inkNormal)
                        .accessibility(.tileDescription)
                }
                .padding(.vertical, verticalTextPadding)

                TextStrut(.callout)
                    .padding(.vertical, verticalTextPadding)

                if idealSize.horizontal == nil {
                    Spacer(minLength: 0)
                }

                inactiveButtonLink
            }
            .padding(.horizontal, .medium)
        }
    }

    @ViewBuilder var inactiveButtonLink: some View {
        switch disclosure {
            case .none, .icon:
                EmptyView()
            case .buttonLink(let label, let style):
                ButtonLink(label, colorStyle: style)
                    .disabled(true)
                    .padding(.vertical, -.xxxSmall)
                    .accessibility(.tileDisclosureButtonLink)
        }
    }

    @ViewBuilder var disclosureIcon: some View {
        switch disclosure {
            case .none, .buttonLink:
                EmptyView()
            case .icon(let icon, _) where variant == .native && icon == .chevronRight:
                // The system disclosure indicator.
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .padding(.leading, .xSmall)
                    .accessibility(.tileDisclosureIcon)
            case .icon(let icon, _):
                Icon(content: icon)
                    .foregroundColor(.inkNormal)
                    .padding(.leading, .xSmall)
                    .accessibility(.tileDisclosureIcon)
        }
    }

    @ViewBuilder var separator: some View {
        if isInsideTileGroup, isTileSeparatorVisible {
            Separator()
                .padding(.leading, .medium)
        }
    }

    var separatorPadding: CGFloat {
        iconContent.isEmpty ? .medium : .xxxLarge
    }
    
    var tileBorderStyle: TileBorderStyle {
        showBorder && isInsideTileGroup == false ? .default : .none
    }
    
    var isHeaderEmpty: Bool {
        title.isEmpty && description.isEmpty && iconContent.isEmpty
    }
}

// MARK: - Inits
public extension Tile {
    
    /// Creates Zuper Tile component with custom content.
    ///
    /// - Parameters:
    ///   - style: Appearance of tile. Can be styled to match iOS default table row.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        disclosure: TileDisclosure = .icon(.chevronRight),
        showBorder: Bool = true,
        status: Status? = nil,
        backgroundColor: BackgroundColor? = nil,
        titleStyle: Heading.Style = .headline,
        descriptionColor: TextColor = .inkNormal,
        action: @escaping () -> Void = {},
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.description = description
        self.iconContent = icon
        self.disclosure = disclosure
        self.showBorder = showBorder
        self.status = status
        self.backgroundColor = backgroundColor
        self.titleStyle = titleStyle
        self.descriptionColor = descriptionColor
        self.action = action
        self.content = content()
    }
    
    /// Creates Zuper Tile component.
    ///
    /// - Parameters:
    ///   - style: Appearance of tile. Can be styled to match iOS default table row.
    init(
        _ title: String = "",
        description: String = "",
        icon: Icon.Content = .none,
        disclosure: TileDisclosure = .icon(.chevronRight),
        showBorder: Bool = true,
        status: Status? = nil,
        backgroundColor: BackgroundColor? = nil,
        titleStyle: Heading.Style = .headline,
        descriptionColor: TextColor = .inkNormal,
        action: @escaping () -> Void = {}
    ) where Content == EmptyView {
        self.init(
            title,
            description: description,
            icon: icon,
            disclosure: disclosure,
            showBorder: showBorder,
            status: status,
            backgroundColor: backgroundColor,
            titleStyle: titleStyle,
            descriptionColor: descriptionColor,
            action: action,
            content: { EmptyView() }
        )
    }
}

// MARK: - Modifiers
public extension Tile {

    /// Sets the visibility of the separator associated with this tile.
    ///
    /// Only applies if this tile is contained in a ``TileGroup``.
    ///
    /// - Parameter isVisible: Whether the separator is visible or not.
    func tileSeparator(_ isVisible: Bool) -> some View {
        self
            .environment(\.isTileSeparatorVisible, isVisible)
    }
}

// MARK: - Types
public extension Tile {

    typealias BackgroundColor = (normal: Color, active: Color)
}

// MARK: - Previews
struct TilePreviews: PreviewProvider {

    static let title = "Title"
    static let description = "Description"
    static let descriptionMultiline = """
        Description with <strong>very</strong> <ref>very</ref> <u>very</u> long multiline \
        description and <u>formatting</u> with <applink1>links</applink1>
        """

    static var previews: some View {
        PreviewWrapper {
            zuper
            standalone
            intrinsic
            sizing
            storybook
            storybookMix
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var zuper: some View {
        VStack(spacing: .medium) {
            Tile("Zuper Title", description: "Zuper description", icon: gridIcon, disclosure: .icon(.chevronRight), showBorder: true, status: .none, backgroundColor: .none, titleStyle: .headline, descriptionColor: .inkNormal)
        }
    }

    static var sizing: some View {
        VStack(spacing: .medium) {
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Tile("Height \(state.wrappedValue)", description: description, icon: gridIcon)
                }
            }
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Tile("Height \(state.wrappedValue)", icon: gridIcon)
                }
            }
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Tile(description: "Height \(state.wrappedValue)", icon: gridIcon)
                }
            }
            StateWrapper(initialState: CGFloat(0)) { state in
                ContentHeightReader(height: state) {
                    Tile("Height \(state.wrappedValue)")
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .previewDisplayName("Sizing")
    }

    static var standalone: some View {
        Tile(title, description: description, icon: gridIcon)
            .previewDisplayName("Standalone")
    }

    static var intrinsic: some View {
        Tile(title, description: description, icon: gridIcon)
            .idealSize()
            .previewDisplayName("Intrinsic")
    }

    static var storybook: some View {
        VStack(spacing: .large) {
            Tile(title)
            Tile(title, icon: .alertCircle)
            Tile(title, description: description)
            Tile(title, description: description, icon: .alertCircle)
            Tile {
                contentPlaceholder
            }
        }
    }

    @ViewBuilder static var storybookMix: some View {
        VStack(spacing: .large) {
            Tile("Title with very very very very very long multiline text", description: descriptionMultiline, icon: .alert) {
                contentPlaceholder
            }
            Tile(title, description: description, icon: gridIcon, status: .info)
            Tile("SF Symbol", description: description, icon: .sfSymbol("info.circle.fill"), status: .critical)
            Tile(title, description: description, icon: .alertCircle, disclosure: .buttonLink("Action", style: .destructive))
            Tile(title, description: description, icon: .alertCircle, disclosure: .icon(gridIcon))
            Tile(disclosure: .none) {
                contentPlaceholder
            }
            Tile("Tile with custom content", disclosure: .none) {
                contentPlaceholder
            }
            Tile(
                "Tile with no border",
                description: descriptionMultiline,
                icon: gridIcon,
                showBorder: false
            )
        }
    }

    static var snapshot: some View {
        storybook
            .padding(.medium)
    }
}

struct TileDynamicTypePreviews: PreviewProvider {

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
        TilePreviews.storybook
    }
}
