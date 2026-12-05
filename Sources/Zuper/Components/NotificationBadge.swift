import SwiftUI

/// Shows simple, non-interactive information in a circular badge.
/// Native variant: the same system colours as ``Badge``, no outline.
public struct NotificationBadge: View {

    @Environment(\.zuperVariant) private var variant

    public static let verticalPadding: CGFloat = 5
    public static let textSize: TextSize = .caption

    let content: Content
    let style: Badge.Style

    public var body: some View {
        if isEmpty == false {
            let isNative = variant == .native
            HStack(spacing: 0) {
                contentView
                    .foregroundColor(Color(isNative ? style.nativeLabelColor : style.labelColor))

                TextStrut(Self.textSize)
                    .padding(.vertical, Self.verticalPadding)
            }
            .frameWidthAtLeastHeight()
            .background(
                (isNative ? AnyView(style.nativeBackground) : AnyView(style.background))
                    .clipShape(shape)
            )
            .overlay(
                shape
                    .strokeBorder(isNative ? .clear : style.outlineColor, lineWidth: BorderWidth.thin)
            )
            .fixedSize()
        }
    }

    @ViewBuilder var contentView: some View {
        switch content {
            case .text(let text):
                ZText(
                    text,
                    size: Self.textSize,
                    color: .none,
                    weight: .medium
                )
                .padding(.vertical, Self.verticalPadding)
            case .icon(let icon):
                Icon(content: icon, size: .text(Self.textSize))
        }
    }

    var shape: some InsettableShape {
        Circle()
    }

    var isEmpty: Bool {
        switch content {
            case .text(let text):   return text.isEmpty
            case .icon(let icon):   return icon.isEmpty
        }
    }
}

// MARK: - Inits
public extension NotificationBadge {
    
    /// Creates Zuper NotificationBadge component containing text.
    @available(*, deprecated, message: "Use Badge: Badge(count, style: .status(.info, inverted: true)) draws a circle for one digit and a capsule for more. In a List row or tab bar use SwiftUI .badge(n).")
    init(_ label: String, style: Badge.Style = .neutral) {
        self.init(content: .text(label), style: style)
    }

    /// Creates Zuper NotificationBadge component containing an icon.
    @available(*, deprecated, message: "Use Badge: Badge(count, style: .status(.info, inverted: true)) draws a circle for one digit and a capsule for more. In a List row or tab bar use SwiftUI .badge(n).")
    init(_ icon: Icon.Content, style: Badge.Style = .neutral) {
        self.init(content: .icon(icon), style: style)
    }
}

// MARK: - Types
public extension NotificationBadge {

    enum Content {
        case icon(Icon.Content)
        case text(String)
    }
}

// MARK: - Previews

/// Previews build badges without the deprecated public inits.
extension NotificationBadge {
    static func preview(_ label: String, style: Badge.Style = .neutral) -> Self { .init(content: .text(label), style: style) }
    static func preview(_ icon: Icon.Content, style: Badge.Style = .neutral) -> Self { .init(content: .icon(icon), style: style) }
}

struct NotificationBadgePreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            standalone
            sizing
            storybook
            storybookMix
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }

    static var standalone: some View {
        VStack(spacing: 0) {
            NotificationBadge.preview("9")
            NotificationBadge.preview("")  // EmptyView
        }
    }

    static var sizing: some View {
        StateWrapper(initialState: CGFloat(0)) { state in
            ContentHeightReader(height: state) {
                NotificationBadge.preview("\(Int(state.wrappedValue))")
            }
        }
        .previewDisplayName("Bage displays height")
    }

    static var storybook: some View {
        VStack(alignment: .leading, spacing: .xLarge) {
            VStack(alignment: .leading, spacing: .medium) {
                badges(.light)
                badges(.lightInverted)
            }

            badges(.neutral)

            statusBadges(.info)
            statusBadges(.success)
            statusBadges(.warning)
            statusBadges(.critical)
        }
    }

    static var storybookMix: some View {
        VStack(alignment: .leading, spacing: .xLarge) {
            HStack(spacing: .small) {
                NotificationBadge.preview(icon("checkmark"), style: .custom(
                        labelColor: .blueDark,
                        outlineColor: .blueDark,
                        backgroundColor: .whiteNormal
                    )
                )
            }

            HStack(spacing: .small) {
                NotificationBadge.preview(icon("checkmark"))
                NotificationBadge.preview(.sfSymbol("ant.fill"))
            }
        }
        .previewDisplayName("Mix")
    }

    static var snapshot: some View {
        storybook
            .padding(.medium)
    }

    static func badges(_ style: Badge.Style) -> some View {
        HStack(spacing: .medium) {
            NotificationBadge.preview(.grid, style: style)
            NotificationBadge.preview("1", style: style)
        }
    }

    static func statusBadges(_ status: Status) -> some View {
        VStack(alignment: .leading, spacing: .medium) {
            badges(.status(status))
            badges(.status(status, inverted: true))
        }
        .previewDisplayName("\(String(describing: status).titleCased)")
    }
}

struct NotificationBadgeDynamicTypePreviews: PreviewProvider {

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
        NotificationBadgePreviews.standalone
        NotificationBadge.preview("1")
    }
}
