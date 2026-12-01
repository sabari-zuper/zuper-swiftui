import SwiftUI

/// How Zuper components render (IOS-4997).
///
/// - ``zuper``: the Zuper look, unchanged from 3.0.13. The default, so existing screens never change.
/// - ``native``: Apple's own controls, system text styles (true Dynamic Type), semantic colours
///   (`.label`, `.secondaryLabel`, `.separator`…) and, on iOS 26, Liquid Glass, following the iOS 26
///   Human Interface Guidelines. It reads only system values, so it follows iOS updates on its own.
///
/// Opt a screen (or any container) in once; every Zuper component inside picks it up:
///
/// ```swift
/// CustomFieldsView()
///     .zuperVariant(.native)
/// ```
public enum ZuperVariant: Sendable, CaseIterable {
    case zuper
    case native
}

public extension EnvironmentValues {
    /// The variant Zuper components render in. Defaults to ``ZuperVariant/zuper``.
    @Entry var zuperVariant: ZuperVariant = .zuper
}

public extension View {
    /// Renders every Zuper component inside this view in `variant`.
    func zuperVariant(_ variant: ZuperVariant) -> some View {
        environment(\.zuperVariant, variant)
    }
}
