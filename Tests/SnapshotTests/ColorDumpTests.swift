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
        }
        for (name, color) in Self.system {
            print("COLOR|system|\(name)|\(rgba(color, light))|\(rgba(color, dark))")
        }
    }
}
