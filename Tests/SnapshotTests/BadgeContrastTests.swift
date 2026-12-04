import UIKit
import XCTest
@testable import Zuper
/// Native status badges must stay readable: text on the tint and white on the solid fill at >= 4.5:1 (WCAG AA),
/// light and dark, on every page background (review 16/33).
final class BadgeContrastTests: XCTestCase {
    func comps(_ c: UIColor) -> (CGFloat, CGFloat, CGFloat) { var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0; c.getRed(&r, green: &g, blue: &b, alpha: &a); return (r, g, b) }
    func lum(_ c: UIColor) -> CGFloat { let (r, g, b) = comps(c); func l(_ x: CGFloat) -> CGFloat { x <= 0.03928 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }; return 0.2126 * l(r) + 0.7152 * l(g) + 0.0722 * l(b) }
    func ratio(_ a: UIColor, _ b: UIColor) -> CGFloat { let x = lum(a), y = lum(b); return (max(x, y) + 0.05) / (min(x, y) + 0.05) }
    func test_nativeStatusBadgesMeetWCAGAA() {
        var worst: CGFloat = 99
        for style in [UIUserInterfaceStyle.light, .dark] {
            let t = UITraitCollection(userInterfaceStyle: style)
            for s in [Status.info, .success, .warning, .critical] {
                for page in [UIColor.secondarySystemGroupedBackground, .systemGroupedBackground, .systemBackground] {
                    let tint = page.resolvedColor(with: t).mixed(with: s.nativeUIColor.resolvedColor(with: t), by: 0.15)
                    worst = min(worst, ratio(s.nativeTintedTextColor.resolvedColor(with: t), tint))
                }
                worst = min(worst, ratio(.white, s.nativeSolidFillColor.resolvedColor(with: t)))
            }
        }
        XCTAssertGreaterThanOrEqual(worst, 4.5, "worst native status badge contrast")
    }
}
