import SwiftUI

struct TimelineIndicator: View {

    public static let indicatorDiameter: CGFloat = Icon.Size.comfortable.value

    @Environment(\.sizeCategory) var sizeCategory
    @Environment(\.accessibilityReduceMotion) var isReduceMotionEnabled
    @Environment(\.zuperVariant) private var variant

    /// Native: system status colours and the system background behind indicators.
    private var color: Color { variant == .native ? type.nativeColor : type.color }
    private var fill: Color { variant == .native ? Color(uiColor: .systemBackground) : .whiteNormal }

    let type: TimelineItemType

    @State var animationLoopTrigger = false

    var body: some View {
        indicator
            .frame(
                width: TimelineIndicator.indicatorDiameter * sizeCategory.ratio,
                height: TimelineIndicator.indicatorDiameter * sizeCategory.ratio
            )
            .alignmentGuide(.firstTextBaseline){ dimensions in
                iconContentBaselineOffset(height: dimensions.height)
            }
            .onAppear { animationLoopTrigger = !isReduceMotionEnabled }
    }

    @ViewBuilder var indicator: some View {
        switch type {
            case .future, .present(nil):
                icon
        case .present(.warning), .present(.critical), .present(.success), .present(.neutral):
                Circle()
                    .frame(
                        width: (animationLoopTrigger ? .medium : .xMedium) * sizeCategory.ratio,
                        height: (animationLoopTrigger ? .medium : .xMedium) * sizeCategory.ratio
                    )
                    .foregroundColor(animationLoopTrigger ? Color.clear : color.opacity(0.1))
                    .animation(animation, value: animationLoopTrigger)
                    .overlay(icon)
            case .past:
                Circle()
                    .foregroundColor(color.opacity(0.1))
                    .frame(width: .xMedium * sizeCategory.ratio, height: .xMedium * sizeCategory.ratio)
                    .overlay(icon)
        }
    }

    @ViewBuilder var icon: some View {
        switch type {
        case .future:
            Circle()
                .strokeBorder(color, lineWidth: 2)
                .background(Circle().fill(fill))
                .frame(width: .small * sizeCategory.ratio, height: .small * sizeCategory.ratio)
        case .present(nil):
            ZStack(alignment: .center) {
                Circle()
                    .frame(
                        width: (animationLoopTrigger ? .medium : .xMedium) * sizeCategory.ratio,
                        height: (animationLoopTrigger ? .medium : .xMedium) * sizeCategory.ratio
                    )
                    .animation(animation, value: animationLoopTrigger)
                    .foregroundColor(color.opacity(0.1))
                
                Circle()
                    .strokeBorder(color, lineWidth: 2)
                    .background(Circle().fill(fill))
                    .frame(width: .small * sizeCategory.ratio, height: .small * sizeCategory.ratio)
                
                Circle()
                    .frame(width: .xxSmall * sizeCategory.ratio, height: .xxSmall * sizeCategory.ratio)
                    .scaleEffect(animationLoopTrigger ? .init(width: 0.5, height: 0.5) : .init(width: 1, height: 1))
                    .foregroundColor(animationLoopTrigger ? Color.clear : color)
                    .animation(animation, value: animationLoopTrigger)
                
            }
        case .present(.warning), .present(.critical), .present(.success), .present(.neutral), .past:
            type.iconSymbol
                .background(Circle().fill(fill).padding(2))
        }
    }

    var animation: Animation {
        Animation.easeInOut.repeatForever().speed(0.25)
    }

    func iconContentBaselineOffset(height: CGFloat) -> CGFloat {
        Icon.Size.small.textBaselineAlignmentGuide(sizeCategory: sizeCategory, height: height)
    }
}
