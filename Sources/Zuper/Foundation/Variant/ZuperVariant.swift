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

/// System list and alert metrics the native variant uses where SwiftUI has no API for them, measured from
/// Apple's own `List(.insetGrouped)`, `Form` and `.alert` on the iOS 17.5, 26.5 and 27.2 simulators
/// (IOS-4997 native audit). Rows built from these match a system list row pixel for pixel.
/// ponytail: measured constants; re-run the audit (`scripts/audit-capture.sh`) on every new iOS.
public enum NativeMetrics {

    /// Corner radius of an inset-grouped section: 24 pt on iOS 26+, 10 pt before.
    public static var sectionCornerRadius: CGFloat {
        if #available(iOS 26, *) { return 24 }
        return 10
    }

    /// Side margin of an inset-grouped section from the screen edge: 16 pt on iOS 26+, 20 pt before.
    public static var sectionMargin: CGFloat {
        if #available(iOS 26, *) { return 16 }
        return 20
    }

    /// Vertical space between two sections.
    public static let sectionSpacing: CGFloat = 35

    /// Leading (and trailing) inset of row content inside a section: 20 pt on iOS 27+, 16 pt on iOS 26,
    /// 20 pt before.
    public static var rowInset: CGFloat {
        if #available(iOS 27, *) { return 20 }
        if #available(iOS 26, *) { return 16 }
        return 20
    }

    /// Minimum height of a list row: 52 pt on iOS 27, 56 pt on iOS 26, 44 pt before. Rows grow past it
    /// with their content (Dynamic Type), like system rows.
    public static var rowMinHeight: CGFloat {
        if #available(iOS 27, *) { return 52 }
        if #available(iOS 26, *) { return 56 }
        return 44
    }

    /// Vertical layout margin of a list row (UIKit's 11 pt): the space kept around content that is taller
    /// than ``rowMinHeight``.
    public static let rowVerticalPadding: CGFloat = 11

    /// The row margin at the current text size: system rows grow theirs at about a third of the Dynamic Type
    /// rate (measured at accessibility XL, iOS 26 / 27). Pass a `@ScaledMetric(relativeTo: .body)` of
    /// ``rowVerticalPadding``.
    public static func rowVerticalPadding(scaled: CGFloat) -> CGFloat {
        rowVerticalPadding + (scaled - rowVerticalPadding) / 3 - legacyRowTrim
    }

    /// iOS 17: one line of `.body` is taller there, so a row with the 11 pt margin came out 46.3 pt instead of Apple's
    /// 44 (F25, review 26/33).
    static var legacyRowTrim: CGFloat {
        if #available(iOS 26, *) { return 0 }
        return 1.15
    }

    /// Thickness of a List row separator: 1 pt on iOS 26+, one pixel before. Drawn in `.separator`, which is
    /// exactly the List line on every version (measured on 27.2 / 26.5 / 17.5, light and dark).
    public static var separatorThickness: CGFloat {
        if #available(iOS 26, *) { return 1 }
        return .hairline
    }

    /// Insets of a row separator inside a section: it starts at the row text and, on iOS 26+, also stops the same
    /// inset short of the trailing edge (iOS 17 runs it to the edge). Measured on 27.2 / 26.5 / 17.5 (review 27/33).
    /// Use: `Separator().padding(NativeMetrics.rowSeparatorInsets)`.
    public static var rowSeparatorInsets: EdgeInsets {
        if #available(iOS 26, *) { return EdgeInsets(top: 0, leading: rowInset, bottom: 0, trailing: rowInset) }
        return EdgeInsets(top: 0, leading: rowInset, bottom: 0, trailing: 0)
    }

    /// Section header and footer placement, measured against `List(.insetGrouped)` sections on 27.2 / 26.5 /
    /// 17.5 (review 8/33). The header sits inside the space between sections (``sectionHeaderOverlap``), as
    /// Apple's does, so cards keep ``sectionSpacing`` without extra room for the header.
    public static var sectionHeaderSpacing: CGFloat {
        if #available(iOS 26, *) { return 10 }
        return 6
    }
    public static var sectionHeaderOverlap: CGFloat {
        if #available(iOS 26, *) { return 7.6 }
        return 0.3
    }
    /// How far a section footer sits inside the space below its section (Apple places it partly in the gap): with
    /// ``sectionHeaderOverlap`` this reproduces Apple's gaps for footer-only, header-only and footer + header
    /// (measured on 27.2 / 26.5, review 26/33).
    public static var sectionFooterOverlap: CGFloat {
        if #available(iOS 26, *) { return 11.4 }
        return 5.4
    }
    public static var sectionFooterSpacing: CGFloat {
        if #available(iOS 27, *) { return 8 }
        if #available(iOS 26, *) { return 10 }
        return 8
    }

    /// Vertical inset of free content (a paragraph) in a section, measured against a Text row in
    /// `List(.insetGrouped)`: 15 pt on iOS 26+, 13 pt before.
    public static var freeContentVerticalInset: CGFloat {
        if #available(iOS 26, *) { return 15 }
        return 13
    }

    /// A label-above-value field row, measured against the Contacts app's field rows on 27.2 / 26.5 / 17.5
    /// (review 9/33): spacing between label and value, and extra vertical room on top of the row margin.
    public static var fieldLabelSpacing: CGFloat {
        if #available(iOS 26, *) { return 0 }
        return 4
    }
    public static var fieldExtraVerticalPadding: CGFloat {
        if #available(iOS 26, *) { return 3.5 }
        return 2
    }

    /// Extra vertical margin of a List row with a title and a secondary line, measured on 27.2 / 26.5 / 17.5.
    public static var subtitleRowExtraPadding: CGFloat {
        if #available(iOS 26, *) { return 4 }
        return 2 + legacyRowTrim
    }

    /// Indent of rows inside an expanded `DisclosureGroup`.
    public static let disclosureIndent: CGFloat = 20

    /// System alert: 320 pt wide; corner radius about 38 pt on iOS 27, 35 pt on iOS 26, 14 pt before.
    static let alertWidth: CGFloat = 320
    static var alertCornerRadius: CGFloat {
        if #available(iOS 27, *) { return 38 }
        if #available(iOS 26, *) { return 35 }
        return 14
    }
}

public extension View {
    /// Pads row content the way a system list row is padded in the current variant: the system row
    /// insets in `.native` (``NativeMetrics``), the Zuper row padding otherwise. Use it for rows you
    /// build from ``KeyValue``, ``Text`` or your own content inside a ``Card``.
    func zuperRowPadding() -> some View {
        modifier(RowPadding())
    }
}

private struct RowPadding: ViewModifier {
    @Environment(\.zuperVariant) private var variant
    /// Grows with Dynamic Type like a system row's margins.
    @ScaledMetric(relativeTo: .body) private var scaledPadding = NativeMetrics.rowVerticalPadding

    func body(content: Content) -> some View {
        if variant == .native {
            content
                .padding(.horizontal, NativeMetrics.rowInset)
                .padding(.vertical, NativeMetrics.rowVerticalPadding(scaled: scaledPadding))
                .frame(minHeight: NativeMetrics.rowMinHeight)
        } else {
            content
                .padding(.horizontal, .medium)
                .padding(.vertical, .small)
        }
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

    /// Text on a 15 % tint of the status colour (badges): the system colour shaded until it reads at 4.5:1 or more
    /// (WCAG AA) on the tint over a card, the grouped background or the plain background, in light and dark mode
    /// (computed on iOS 27.2, review 16/33). Darker in light mode, lighter in dark mode, as Increase Contrast does.
    var nativeTintedTextColor: UIColor {
        let (light, dark): (CGFloat, CGFloat) = switch self {
        case .info:     (0.29, 0.06)
        case .success:  (0.43, 0.02)
        case .warning:  (0.42, 0.02)
        case .critical: (0.29, 0.10)
        }
        return UIColor { traits in
            let base = self.nativeUIColor.resolvedColor(with: traits)
            return traits.userInterfaceStyle == .dark ? base.mixed(with: .white, by: dark) : base.mixed(with: .black, by: light)
        }
    }

    /// A solid status fill that white text reads on at 4.5:1 or more, light and dark (review 16/33).
    var nativeSolidFillColor: UIColor {
        let amount: CGFloat = switch self {
        case .info:     0.19
        case .success:  0.37
        case .warning:  0.34
        case .critical: 0.16
        }
        return UIColor { traits in self.nativeUIColor.resolvedColor(with: traits).mixed(with: .black, by: amount) }
    }

    /// The solid fill pressed: 15 % darker again (Button's active state, decision C3).
    var nativeSolidFillPressedColor: UIColor {
        UIColor { traits in self.nativeSolidFillColor.resolvedColor(with: traits).mixed(with: .black, by: 0.15) }
    }
}

extension UIColor {
    /// Linear mix in sRGB: `amount` 0 keeps the colour, 1 gives `other`.
    func mixed(with other: UIColor, by amount: CGFloat) -> UIColor {
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        other.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return UIColor(red: r1 + (r2 - r1) * amount, green: g1 + (g2 - g1) * amount,
                       blue: b1 + (b2 - b1) * amount, alpha: a1)
    }
}

public extension View {
    /// Renders every Zuper component inside this view in `variant`.
    func zuperVariant(_ variant: ZuperVariant) -> some View {
        environment(\.zuperVariant, variant)
    }
}

extension View {
    /// iOS 17: Apple sizes a 44 pt row by its text and centres a taller accessory (icon tile, switch) in it without
    /// margins; SwiftUI padding would add the row margins around the accessory too (F25, review 26/33). This lets the
    /// accessory overflow its layout height by `overflow` on iOS 17 only; it is drawn at full size.
    /// ponytail: measured for the 30 pt icon tile and the 31 pt switch; re-check with scripts/audit-cards.py List.
    @ViewBuilder func legacyRowAccessory(overflow: CGFloat) -> some View {
        if #available(iOS 26, *) {
            self
        } else {
            self.padding(.vertical, -overflow / 2)
        }
    }
}
