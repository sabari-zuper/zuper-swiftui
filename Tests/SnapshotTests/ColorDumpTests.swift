import SwiftUI
import UIKit
import XCTest
@testable import Zuper

/// Prints every Zuper colour token and the system colours, resolved by iOS in light and dark, for the guide's
/// colour comparison page (`scripts/color-compare.py` reads the `COLOR|` lines from the test log).
/// Run: `xcodebuild test -scheme Zuper-Package -destination '…' -only-testing:SnapshotTests/ColorDumpTests`.
final class ColorDumpTests: XCTestCase {

    private static let tokens = [
        "Ink Dark", "Ink Dark Hover", "Ink Dark Active", "Ink Normal", "Ink Normal Hover", "Ink Normal Active",
        "Ink Light", "Ink Light Hover", "Ink Light Active",
        "Cloud Dark", "Cloud Dark Hover", "Cloud Dark Active", "Cloud Normal", "Cloud Normal Hover", "Cloud Normal Active",
        "Cloud Light", "Cloud Light Hover", "Cloud Light Active",
        "White", "White Darker", "White Lighter", "Screen", "Icon Primary", "Icon Secondary",
        "Product Dark", "Product Dark Hover", "Product Dark Active", "Product Normal", "Product Normal Hover",
        "Product Normal Active", "Product Light", "Product Light Hover", "Product Light Active",
        "Product Dark v2", "Product Dark Hover v2", "Product Dark Active v2", "Product Normal v2", "Product Normal Hover v2",
        "Product Normal Active v2", "Product Light v2", "Product Light Hover v2", "Product Light Active v2",
        "Blue Dark", "Blue Dark Hover", "Blue Dark Active", "Blue Normal", "Blue Normal Hover", "Blue Normal Active",
        "Blue Light", "Blue Light Hover", "Blue Light Active",
        "Green Dark", "Green Dark Hover", "Green Dark Active", "Green Normal", "Green Normal Hover", "Green Normal Active",
        "Green Light", "Green Light Hover", "Green Light Active",
        "Orange Dark", "Orange Dark Hover", "Orange Dark Active", "Orange Normal", "Orange Normal Hover",
        "Orange Normal Active", "Orange Light", "Orange Light Hover", "Orange Light Active",
        "Red Dark", "Red Dark Hover", "Red Dark Active", "Red Normal", "Red Normal Hover", "Red Normal Active",
        "Red Light", "Red Light Hover", "Red Light Active",
        "Indico Dark", "Indico Dark Hover", "Indico Normal", "Indico Normal Hover", "Indico Light", "Indico Light Hover",
        "Indico Light Active"
    ]

    /// The token as the package defines it today (4.0.0: status and neutrals are system colours, C3 / C4). Tokens without a
    /// Swift accessor (Product v2) are only the asset.
    private static let current: [String: UIColor] = [
        "Ink Dark": .inkDark,
        "Ink Dark Hover": .inkDarkHover,
        "Ink Dark Active": .inkDarkActive,
        "Ink Normal": .inkNormal,
        "Ink Normal Hover": .inkNormalHover,
        "Ink Normal Active": .inkNormalActive,
        "Ink Light": .inkLight,
        "Ink Light Hover": .inkLightHover,
        "Ink Light Active": .inkLightActive,
        "Cloud Dark": .cloudDark,
        "Cloud Dark Hover": .cloudDarkHover,
        "Cloud Dark Active": .cloudDarkActive,
        "Cloud Normal": .cloudNormal,
        "Cloud Normal Hover": .cloudNormalHover,
        "Cloud Normal Active": .cloudNormalActive,
        "Cloud Light": .cloudLight,
        "Cloud Light Hover": .cloudLightHover,
        "Cloud Light Active": .cloudLightActive,
        "White": .whiteNormal,
        "White Darker": .whiteDarker,
        "White Lighter": .whiteLighter,
        "Screen": UIColor(Color.screen),
        "Icon Primary": .iconPrimary,
        "Icon Secondary": .iconSecondary,
        "Product Dark": .productDark,
        "Product Dark Hover": .productDarkHover,
        "Product Dark Active": .productDarkActive,
        "Product Normal": .productNormal,
        "Product Normal Hover": .productNormalHover,
        "Product Normal Active": .productNormalActive,
        "Product Light": .productLight,
        "Product Light Hover": .productLightHover,
        "Product Light Active": .productLightActive,
        "Blue Dark": .blueDark,
        "Blue Dark Hover": .blueDarkHover,
        "Blue Dark Active": .blueDarkActive,
        "Blue Normal": .blueNormal,
        "Blue Normal Hover": .blueNormalHover,
        "Blue Normal Active": .blueNormalActive,
        "Blue Light": .blueLight,
        "Blue Light Hover": .blueLightHover,
        "Blue Light Active": .blueLightActive,
        "Green Dark": .greenDark,
        "Green Dark Hover": .greenDarkHover,
        "Green Dark Active": .greenDarkActive,
        "Green Normal": .greenNormal,
        "Green Normal Hover": .greenNormalHover,
        "Green Normal Active": .greenNormalActive,
        "Green Light": .greenLight,
        "Green Light Hover": .greenLightHover,
        "Green Light Active": .greenLightActive,
        "Orange Dark": .orangeDark,
        "Orange Dark Hover": .orangeDarkHover,
        "Orange Dark Active": .orangeDarkActive,
        "Orange Normal": .orangeNormal,
        "Orange Normal Hover": .orangeNormalHover,
        "Orange Normal Active": .orangeNormalActive,
        "Orange Light": .orangeLight,
        "Orange Light Hover": .orangeLightHover,
        "Orange Light Active": .orangeLightActive,
        "Red Dark": .redDark,
        "Red Dark Hover": .redDarkHover,
        "Red Dark Active": .redDarkActive,
        "Red Normal": .redNormal,
        "Red Normal Hover": .redNormalHover,
        "Red Normal Active": .redNormalActive,
        "Red Light": .redLight,
        "Red Light Hover": .redLightHover,
        "Red Light Active": .redLightActive,
        "Indico Dark": .indicoDark,
        "Indico Dark Hover": .indicoDarkHover,
        "Indico Normal": .indicoNormal,
        "Indico Normal Hover": .indicoNormalHover,
        "Indico Light": .indicoLight,
        "Indico Light Hover": .indicoLightHover,
        "Indico Light Active": .indicoLightActive,
    ]

    private static let system: [(String, UIColor)] = [
        ("label", .label), ("secondaryLabel", .secondaryLabel), ("tertiaryLabel", .tertiaryLabel),
        ("quaternaryLabel", .quaternaryLabel), ("separator", .separator), ("opaqueSeparator", .opaqueSeparator),
        ("systemFill", .systemFill), ("secondarySystemFill", .secondarySystemFill),
        ("tertiarySystemFill", .tertiarySystemFill), ("quaternarySystemFill", .quaternarySystemFill),
        ("systemBackground", .systemBackground), ("secondarySystemBackground", .secondarySystemBackground),
        ("systemGroupedBackground", .systemGroupedBackground),
        ("secondarySystemGroupedBackground", .secondarySystemGroupedBackground),
        ("systemGray", .systemGray), ("systemGray2", .systemGray2), ("systemGray3", .systemGray3),
        ("systemGray4", .systemGray4), ("systemGray5", .systemGray5), ("systemGray6", .systemGray6),
        ("systemBlue", .systemBlue), ("systemGreen", .systemGreen), ("systemOrange", .systemOrange),
        ("systemRed", .systemRed), ("systemIndigo", .systemIndigo),
        ("blueText", Status.info.nativeTintedTextColor), ("greenText", Status.success.nativeTintedTextColor),
        ("orangeText", Status.warning.nativeTintedTextColor), ("redText", Status.critical.nativeTintedTextColor)
    ]

    func test_dumpColors() {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)
        func rgba(_ color: UIColor, _ traits: UITraitCollection) -> String {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a)
            let c = { (v: CGFloat) in Int((min(max(v, 0), 1) * 255).rounded()) }
            return "\(c(r)),\(c(g)),\(c(b)),\(String(format: "%.3f", a))"
        }
        for name in Self.tokens {
            guard let color = UIColor(named: name, in: .current, compatibleWith: nil) else {
                print("COLOR|token|\(name)|missing|missing"); continue
            }
            print("COLOR|token|\(name)|\(rgba(color, light))|\(rgba(color, dark))")
            let now = Self.current[name] ?? color
            print("COLOR|now|\(name)|\(rgba(now, light))|\(rgba(now, dark))")
        }
        for (name, color) in Self.system {
            print("COLOR|system|\(name)|\(rgba(color, light))|\(rgba(color, dark))")
        }
    }
}
