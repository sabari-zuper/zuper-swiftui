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

/// System values the native variant shares across components.
enum NativeMetrics {
    /// Corner radius of an inset-grouped `List` section, measured on the simulators (IOS-4997): 24 pt on
    /// iOS 26.5, 10 pt on iOS 17.5. SwiftUI exposes no API for it.
    /// ponytail: measured constant; re-measure when a new iOS changes list sections.
    static var sectionCornerRadius: CGFloat {
        if #available(iOS 26, *) { return 24 }
        return 10
    }
}

public extension Status {
    /// The system colour for this status (native variant): adapts to dark mode and Increase Contrast.
    var nativeColor: Color { Color(uiColor: nativeUIColor) }

    var nativeUIColor: UIColor {
        switch self {
        case .info:         return .systemBlue
        case .success:      return .systemGreen
        case .warning:      return .systemOrange
        case .critical:     return .systemRed
        }
    }
}

public extension View {
    /// Renders every Zuper component inside this view in `variant`.
    func zuperVariant(_ variant: ZuperVariant) -> some View {
        environment(\.zuperVariant, variant)
    }
}
