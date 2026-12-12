import SwiftUI

struct TimelineLine: View {
    var height: CGFloat
    var startPointType: TimelineItemType
    var endPointType: TimelineItemType
    @Environment(\.zuperVariant) private var variant

    /// Native: the system status colours (upcoming steps in systemGray4); `.zuper`: the tokens.
    private func lineColor(_ type: TimelineItemType) -> Color {
        guard variant == .native else { return type.color }
        if case .future = type { return Color(uiColor: .systemGray4) }
        return type.nativeColor
    }

    var body: some View {
        coloredLine
            .frame(width: 2, height: height)
    }

    @ViewBuilder var coloredLine: some View {
        if endPointType.isLineDashed {
            linePath
                .fill(lineColor(endPointType))
        } else {
            linePath
                .fill(LinearGradient(
                    colors: [lineColor(startPointType), lineColor(endPointType)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
        }
    }

    var linePath: some Shape {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: height))
        }
        .stroke(style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: endPointType.isLineDashed ? [3, 5] : []))
    }
}
