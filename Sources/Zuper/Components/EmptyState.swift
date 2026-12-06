import SwiftUI

/// Indicates when there’s no data to show, like when a search has no results.
/// Native variant (iOS 17+): `ContentUnavailableView`, with the illustration as its image.
public struct EmptyState: View {

    @Environment(\.zuperVariant) private var variant

    let title: String
    let description: String
    let action: Action
    let imgName: String
    let bundle: Bundle
    /// `nil` when the caller didn't choose a size: native then draws the image at its own size, as
    /// ContentUnavailableView does with a custom image; the Zuper look keeps its 120 pt default (review 32/33).
    let requestedLayout: Illustration.Layout?
    private var layout: Illustration.Layout {
        requestedLayout ?? (variant == .native ? .intrinsic : .frame(maxHeight: 120))
    }

    public var body: some View {
        if variant == .native, #available(iOS 17, *) {
            ContentUnavailableView {
                // A Label, so the system styles the title (bold) and places the image, as Apple's own.
                SwiftUI.Label {
                    SwiftUI.Text(title)
                } icon: {
                    IllustrationImage(name: imgName, bundle: bundle, layout: layout)
                }
            } description: {
                if description.isEmpty == false {
                    SwiftUI.Text(description)
                }
            } actions: {
                actions
            }
        } else {
            zuperBody
        }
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
                // Native: ContentUnavailableView's action is a small bordered button (measured on 27.2, review 32/33).
                Button(label, style: style, size: variant == .native ? .small : .default, action: action)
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
