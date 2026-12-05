import SwiftUI

/// Separates content.
/// 
/// Native variant: a plain separator is SwiftUI's `Divider` (system `.separator` colour, hairline). A
/// labelled one keeps its layout with solid system-coloured lines (Apple has no labelled divider).
/// An explicit `color` or `thickness` is always respected.
///
/// - Important: Component expands horizontally to infinity.
public struct Separator: View {

    @Environment(\.zuperVariant) private var variant

    let label: String
    let labelColor: TextColor
    let customColor: Color?
    let thicknessOption: Thickness

    private var isNative: Bool { variant == .native }
    private var color: Color { customColor ?? (isNative ? Color(uiColor: .separator) : .cloudNormal) }
    private var thickness: CGFloat {
        if isNative, case .default = thicknessOption { return NativeMetrics.separatorThickness }
        return thicknessOption.value
    }

    public var body: some View {
        if label.isEmpty, isNative, customColor == nil, case .default = thicknessOption {
            // Native: a List row separator (`.separator` at the system thickness), not `Divider()`, which on
            // iOS 26+ still draws the older, darker hairline (review 6/33). Like Apple's, it takes no layout height:
            // it is drawn into the bottom edge of the row above, so rows keep the system height (review 26/33).
            Color.clear
                .frame(height: 0)
                .overlay(alignment: .bottom) { line }
        } else if label.isEmpty {
            line
        } else {
            HStack(spacing: isNative ? .xSmall : .xxxSmall) {
                if isNative { line } else { leadingLine }

                Text(label, size: .caption, color: labelColor, weight: .medium, alignment: .center)
                    .layoutPriority(1)

                if isNative { line } else { trailingLine }
            }
        }
    }
    
    @ViewBuilder var line: some View {
        color
            .frame(height: thickness)
    }
    
    @ViewBuilder var leadingLine: some View {
        HStack(spacing: 0) {
            line
            LinearGradient(colors: [color, color.opacity(0)], startPoint: .leading, endPoint: .trailing)
                .frame(width: .large)
                .frame(height: thickness)
        }
    }
    
    @ViewBuilder var trailingLine: some View {
        HStack(spacing: 0) {
            LinearGradient(colors: [color, color.opacity(0)], startPoint: .trailing, endPoint: .leading)
                .frame(width: .large)
                .frame(height: thickness)
            line
        }
    }
}

// MARK: - Inits
public extension Separator {
    
    /// Creates Zuper Separator component.
    ///
    /// - Parameter color: Line colour. `nil` (default) = Cloud Normal in `.zuper`, the system
    ///   `.separator` colour in `.native`.
    init(
        _ label: String = "",
        labelColor: TextColor = .inkNormal,
        color: Color? = nil,
        thickness: Thickness = .default
    ) {
        self.label = label
        self.labelColor = labelColor
        self.customColor = color
        self.thicknessOption = thickness
    }
}

// MARK: - Types
public extension Separator {
    
    enum Thickness {
        case `default`
        case hairline
        case custom(CGFloat)
        
        var value: CGFloat {
            switch self {
            case .`default`:            return 1
            case .hairline:             return .hairline
            case .custom(let value):    return value
            }
        }
    }
}

// MARK: - Previews
struct SeparatorPreviews: PreviewProvider {
    
    public static var previews: some View {
        PreviewWrapper {
            standalone
            storybook
            storybookMix
        }
        .padding(.vertical, .medium)
        .previewLayout(.sizeThatFits)
    }
    
    static var standalone: some View {
        Separator()
    }
    
    static var storybook: some View {
        VStack(spacing: .xLarge) {
            Separator()
            Separator("Separator with label")
        }
    }
    
    static var storybookMix: some View {
        VStack(spacing: .xLarge) {
            Separator("Custom colors", labelColor: .custom(.productDark), color: .blueNormal)
            Separator("Separator with very very very very very long and multiline label")
            Separator("Hairline thickness", thickness: .hairline)
            Separator("Custom thickness", thickness: .custom(.xSmall))
        }
    }
    
    static var snapshot: some View {
        storybook
            .padding(.vertical, .medium)
    }
}

struct SeparatorDynamicTypePreviews: PreviewProvider {
    
    static var previews: some View {
        PreviewWrapper {
            content
                .environment(\.sizeCategory, .extraSmall)
                .previewDisplayName("Dynamic Type - XS")
            content
                .environment(\.sizeCategory, .accessibilityExtraLarge)
                .previewDisplayName("Dynamic Type - XL")
        }
        .padding(.vertical, .medium)
        .previewLayout(.sizeThatFits)
    }
    
    @ViewBuilder static var content: some View {
        SeparatorPreviews.storybook
    }
}
