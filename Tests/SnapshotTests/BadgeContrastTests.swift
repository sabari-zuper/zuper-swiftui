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

    /// Neutral text tokens (decision C4): Ink Dark and Ink Normal (also Ink Light, Icon Secondary) read at >= 4.5:1 on the
    /// card, the screen and the plain background, light and dark.
    func test_inkTextMeetsWCAGAA() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let t = UITraitCollection(userInterfaceStyle: style)
            for (name, text) in [("inkDark", UIColor.inkDark), ("inkNormal", .inkNormal), ("inkLight", .inkLight), ("iconSecondary", .iconSecondary)] {
                let c = text.resolvedColor(with: t)
                var a: CGFloat = 0; c.getRed(nil, green: nil, blue: nil, alpha: &a)
                for page in [UIColor.whiteNormal, .systemGroupedBackground, .systemBackground] {
                    let bg = page.resolvedColor(with: t)
                    let r = ratio(bg.mixed(with: c.withAlphaComponent(1), by: a), bg)
                    XCTAssertGreaterThanOrEqual(r, 4.5, "\(name), \(style == .dark ? "dark" : "light"): \(r)")
                }
            }
        }
    }

    /// Subtle status buttons (.zuper): Dark Hover text on the Light Hover tint, light and dark (decision C3).
    func test_subtleStatusButtonsMeetWCAGAA() {
        let pairs: [(UIColor, UIColor)] = [(.blueDarkHover, .blueLightHover), (.greenDarkHover, .greenLightHover),
                                          (.orangeDarkHover, .orangeLightHover), (.redDarkHover, .redLightHover)]
        for style in [UIUserInterfaceStyle.light, .dark] {
            let t = UITraitCollection(userInterfaceStyle: style)
            for (text, back) in pairs {
                let tint = back.resolvedColor(with: t)
                var a: CGFloat = 0; tint.getRed(nil, green: nil, blue: nil, alpha: &a)
                for page in [UIColor.secondarySystemGroupedBackground, .systemGroupedBackground, .systemBackground] {
                    let bg = page.resolvedColor(with: t).mixed(with: tint.withAlphaComponent(1), by: a)
                    XCTAssertGreaterThanOrEqual(ratio(text.resolvedColor(with: t), bg), 4.5, "\(text) on \(back)")
                }
            }
        }
    }

    /// The status tokens (both variants since 4.0.0, decision C3): Dark text, and its pressed steps, read at >= 4.5:1 on
    /// the Light tint over every page background, light and dark.
    func test_statusTokensDarkOnLightMeetWCAGAA() {
        let families: [(String, UIColor, [UIColor])] = [
            ("blue", .blueLight, [.blueDark, .blueDarkHover, .blueDarkActive]),
            ("green", .greenLight, [.greenDark, .greenDarkHover, .greenDarkActive]),
            ("orange", .orangeLight, [.orangeDark, .orangeDarkHover, .orangeDarkActive]),
            ("red", .redLight, [.redDark, .redDarkHover, .redDarkActive]),
            ("indico", .indicoLight, [.indicoDark, .indicoDarkHover])
        ]
        for style in [UIUserInterfaceStyle.light, .dark] {
            let t = UITraitCollection(userInterfaceStyle: style)
            for (name, light, texts) in families {
                let tint = light.resolvedColor(with: t)
                var a: CGFloat = 0; tint.getRed(nil, green: nil, blue: nil, alpha: &a)
                for page in [UIColor.secondarySystemGroupedBackground, .systemGroupedBackground, .systemBackground] {
                    let bg = page.resolvedColor(with: t).mixed(with: tint.withAlphaComponent(1), by: a)
                    for text in texts {
                        let r = ratio(text.resolvedColor(with: t), bg)
                        XCTAssertGreaterThanOrEqual(r, 4.5, "\(name) Dark on Light, \(style == .dark ? "dark" : "light"): \(r)")
                    }
                }
            }
        }
    }
    /// Native buttons (decision A1, Option 3 + N12): white on filled status / destructive buttons, readable text on subtle
    /// buttons (tint at up to 20 % over the page) and the destructive ButtonLink text, all >= 4.5:1, light and dark.
    func test_nativeButtonsMeetWCAGAA() {
        let filled: [Button.Style] = [.destructive, .status(.info, subtle: false), .status(.success, subtle: false),
                                      .status(.warning, subtle: false), .status(.critical, subtle: false)]
        let subtle: [Button.Style] = [.status(.info, subtle: true), .status(.success, subtle: true),
                                      .status(.warning, subtle: true), .status(.critical, subtle: true)]
        for style in [UIUserInterfaceStyle.light, .dark] {
            let t = UITraitCollection(userInterfaceStyle: style)
            let mode = style == .dark ? "dark" : "light"
            for b in filled {
                let fill = UIColor(b.nativeTint!).resolvedColor(with: t)
                XCTAssertGreaterThanOrEqual(ratio(.white, fill), 4.5, "filled \(b), \(mode)")
            }
            for page in [UIColor.secondarySystemGroupedBackground, .systemGroupedBackground, .systemBackground] {
                let bg = page.resolvedColor(with: t)
                for b in subtle {
                    let tint = UIColor(b.nativeTint!).resolvedColor(with: t)
                    let text = b.nativeSubtleTextColor!.resolvedColor(with: t)
                    XCTAssertGreaterThanOrEqual(ratio(text, bg.mixed(with: tint, by: 0.2)), 4.5, "subtle \(b), \(mode)")
                }
                let link = Status.critical.nativeTintedTextColor.resolvedColor(with: t)
                XCTAssertGreaterThanOrEqual(ratio(link, bg), 4.5, "destructive ButtonLink, \(mode)")
            }
        }
    }
}

