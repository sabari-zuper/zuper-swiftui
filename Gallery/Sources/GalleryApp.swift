import SwiftUI
import Zuper

/// Shows one component's preview states for Maestro (IOS-4997).
///
/// Launch arguments (Maestro `launchApp.arguments`, or `-component Button -variant native`):
/// - `component`: a name from `GalleryCatalog.names`; without it the app lists every component.
/// - `variant`: `zuper` (default) or `native`.
@main
struct GalleryApp: App {

    private let component = UserDefaults.standard.string(forKey: "component")
    private let audit = UserDefaults.standard.string(forKey: "audit")
    private let side = UserDefaults.standard.string(forKey: "side") ?? "zuper"
    private let variant: ZuperVariant = UserDefaults.standard.string(forKey: "variant") == "native" ? .native : .zuper

    var body: some Scene {
        WindowGroup {
            Group {
                if let audit {
                    NavigationStack { AuditPage(page: audit, side: side) }
                } else if let component {
                    ComponentPage(name: component)
                } else {
                    NavigationStack {
                        List(GalleryCatalog.names, id: \.self) { name in
                            NavigationLink(name) { ComponentPage(name: name) }
                        }
                        .navigationTitle("Zuper \(variant == .native ? "native" : "zuper")")
                    }
                }
            }
            .zuperVariant(variant)
        }
    }
}

private struct ComponentPage: View {
    let name: String

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                GalleryCatalog.view(name)
                // Maestro scrolls until this is visible.
                SwiftUI.Text("end of \(name)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .padding()
                    .accessibilityIdentifier("gallery-end")
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .accessibilityIdentifier("gallery-\(name)")
    }
}
