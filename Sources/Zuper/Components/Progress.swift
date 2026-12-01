import SwiftUI

/// Shows how far a task has gone.
///
/// Native variant: SwiftUI `ProgressView(value:)` in the linear style (system track, tint fill).
public struct Progress: View {

    public static let height: CGFloat = 5
    public let progress: CGFloat

    @Environment(\.zuperVariant) private var variant

    public var body: some View {
        if variant == .native {
            ProgressView(value: max(min(1, progress), 0))
                .progressViewStyle(.linear)
        } else {
            zuperBody
        }
    }

    private var zuperBody: some View {
        Capsule()
            .frame(height: Self.height)
            .foregroundColor(Color.cloudNormal)
            .overlay(
                GeometryReader { geometry in
                    Capsule()
                        .foregroundColor(Color.productNormal)
                        .padding(.trailing, geometry.size.width * (1 - max(min(1, progress), 0)))
                        .animation(.easeOut, value: progress)
                },
                alignment: .leading
            )
    }

    public init(_ progress: CGFloat) {
        self.progress = progress
    }
}

// MARK: - Previews
struct ProgressPreviews: PreviewProvider {

    public static var previews: some View {
        PreviewWrapper {
            VStack(spacing: .large) {
                Progress(0)
                Progress(0.1)
                Progress(0.3)
                Progress(0.5)
                Progress(0.8)
                Progress(1)
            }
            .previewDisplayName("Progress")

            StateWrapper(initialState: CGFloat(0)) { progress in
                VStack(spacing: .large) {
                    Progress(progress.wrappedValue)
                    Button("Change") {
                        progress.wrappedValue += 0.25

                        if progress.wrappedValue > 1 {
                            progress.wrappedValue = 0
                        }
                    }
                }
                .previewDisplayName("Live Preview")
            }
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
