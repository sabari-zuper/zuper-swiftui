import SwiftUI

/// Wraps tiles to show related interactions.
///
/// Only ``Tile``s should be used inside of a group.
///
/// Tiles in a group show separators by default, except for the last tile,
/// which is handled automatically and never shows a separator.
///
/// Use ``Tile/tileSeparator(_:)`` to modify separator visibility for a given tile:
///
/// ```swift
/// TileGroup {
///     Tile("Title")
///     Tile("No Separator")
///         .tileSeparator(false)
///     Tile("Title")
/// }
/// ```
/// Native variant: an inset-grouped section (native radius, no shadow).
public struct TileGroup<Content: View>: View {

    @Environment(\.zuperVariant) private var variant
    @ViewBuilder let content: Content

    public var body: some View {
        if isEmpty == false {
            VStack(alignment: .leading, spacing: 0) {
                content
                    .environment(\.isInsideTileGroup, true)
            }
            // hide any last separator automatically by clipping it
            .padding(.bottom, -Separator.Thickness.default.value)
            .modifier(GroupSurface(isNative: variant == .native))
        }
    }

    var isEmpty: Bool {
        content is EmptyView
    }

    /// Creates Zuper TileGroup component as a wrapper for Tile content.
    public init(@ViewBuilder _ content: () -> Content) {
        self.content = content()
    }
}

// MARK: - Previews
struct TileGroupPreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            zuper
            standalone
            intrinsic
            Tile("Standalone Tile", icon: gridIcon)
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var zuper: some View {
        TileGroup {
            Tile("Zuper Tile Group", description: "test")
            Tile("Zuper Tile Group")
            Tile("Zuper Tile Group")
            Tile("Zuper Tile Group")
        }
    }

    static var standalone: some View {
        TileGroup {
            tiles(intrinsic: false)
        }
    }

    static var intrinsic: some View {
        TileGroup {
            tiles(intrinsic: true)
        }
        .idealSize()
        .previewDisplayName("Intrinsic")
    }

    static var storybook: some View {
        standalone
    }

    @ViewBuilder static func tiles(intrinsic: Bool) -> some View {
        Tile("Title")
        Tile("Custom content", icon: gridIcon, action: {}) {
            if intrinsic {
                intrinsicContentPlaceholder
            } else {
                contentPlaceholder
            }
        }
        Tile("Title", description: "No disclosure", icon: .alert, disclosure: .none)
        Tile("No Separator", icon: .alertCircle)
            .tileSeparator(false)
        Tile("Title", description: TilePreviews.description, icon: .alertCircle)
    }

    static var snapshot: some View {
        standalone
            .padding(.medium)
    }
}

/// `.zuper` keeps the exact 3.0.13 modifiers so its pixels match.
private struct GroupSurface: ViewModifier {
    let isNative: Bool

    func body(content: Content) -> some View {
        if isNative {
            content
                .clipShape(RoundedRectangle(cornerRadius: NativeMetrics.sectionCornerRadius, style: .continuous))
        } else {
            content
                .clipShape(RoundedRectangle(cornerRadius: BorderRadius.iOS26))
                .compositingGroup()
                .elevation(.card, shape: .roundedRectangle())
        }
    }
}
