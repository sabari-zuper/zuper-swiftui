import SwiftUI

/// Indicates when there’s no data to show, like when a search has no results.
/// Native variant: a compact empty state (DS-4, IOS-5119): the illustration up to 88 pt, a `.headline` title, a
/// `.subheadline` secondary message and a regular-size button in the caller's style (brand by default). Apple's `ContentUnavailableView` (22 pt bold title,
/// small button) was too loud inside tabs and lists, where Zuper's empty states sit.
public struct EmptyState: View {

    @Environment(\.zuperVariant) private var variant

    let title: String
    let description: String
    let action: Action
    let imgName: String
    let bundle: Bundle
    /// `nil` when the caller didn't choose a size: 120 pt in the Zuper look, up to 88 pt in native.
    let requestedLayout: Illustration.Layout?
    private var layout: Illustration.Layout { requestedLayout ?? .frame(maxHeight: 120) }

    public var body: some View {
        if variant == .native { nativeBody } else { zuperBody }
    }

    private var nativeBody: some View {
        VStack(spacing: 0) {
            if imgName.isEmpty == false {
                IllustrationImage(name: imgName, bundle: bundle, layout: requestedLayout ?? .frame(maxHeight: 88))
                    .padding(.bottom, 12)
            }
            if title.isEmpty == false {
                Text(title, size: .headline, weight: .semibold, alignment: .center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibility(.emptyStateTitle)
            }
            if description.isEmpty == false {
                Text(description, size: .subheadline, color: .secondary, alignment: .center)
                    .padding(.top, 4)
                    .accessibility(.emptyStateDescription)
            }
            if case .button(let label, let style, let action) = action {
                // The caller's style (brand by default, B1) at regular size: ContentUnavailableView's small button was hard
                // to hit, and a grey one too faint for the screen's only action (DS-4, IOS-5119).
                Button(label, style: style, size: .default, action: action)
                    .idealSize()
                    .padding(.top, 14)
                    .accessibility(.emptyStateButton)
            }
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }

    private var zuperBody: some View {
        VStack(spacing: .medium) {
            IllustrationImage(name: imgName, bundle: bundle, layout: layout)
                .padding(.top, .large)
        
            texts
            
            actions
        }
        .accessibilityElement(children: .contain)
    }
    
    @ViewBuilder var texts: some View {
        if title.isEmpty == false || description.isEmpty == false {
            VStack(spacing: .xSmall) {
                Text(title, size: .headline, weight: .semibold, alignment: .center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibility(.emptyStateTitle)
                Text(description, color: .inkNormal, alignment: .center)
                    .accessibility(.emptyStateDescription)
            }
        }
    }
    
    @ViewBuilder var actions: some View {
        switch action {
            case .none:
                EmptyView()
            case .button(let label, let style, let action):
                Button(label, style: style, size: .default, action: action)
                    .idealSize()
                    .accessibility(.emptyStateButton)
        }
    }
}

// MARK: - Types
public extension EmptyState {
    
    enum Action {
        case none
        case button(_ label: String, style: Button.Style = .primary, action: () -> Void = {})
    }
}

// MARK: - Inits
public extension EmptyState {
 
    /// Creates Zuper EmptyState component.
    init(
        _ title: String = "",
        description: String = "",
        action: Action = .none,
        imgName: String = "",
        bundle:Bundle = .current,
        layout: Illustration.Layout? = nil
    ) {
        self.title = title
        self.description = description
        self.imgName = imgName
        self.bundle = bundle
        self.requestedLayout = layout
        self.action = action
    }
}

// MARK: - Previews
struct EmptyStatePreviews: PreviewProvider {

    static let title = "Sorry, we couldn't find that connection."
    static let description = "Try changing up your search a bit. We'll try harder next time."
    static let button = "Adjust search"

    static var previews: some View {
        PreviewWrapper {
            standalone
            subtle
            noAction
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }

    static var storybook: some View {
        VStack(spacing: .xxLarge) {
            standalone
            Separator()
            subtle
            Separator()
            noAction
        }
    }

    static var standalone: some View {
        EmptyState(title, description: description, action: .button(button),imgName: "ic_time")
            .padding(.medium)
    }
    
    static var subtle: some View {
        EmptyState(title, description: description, action: .button(button, style: .secondary),imgName: "ic_time")
            .padding(.medium)
    }
    
    static var noAction: some View {
        EmptyState(title, description: description)
            .padding(.medium)
    }

    static var snapshot: some View {
        standalone
            .padding(.medium)
    }
}
