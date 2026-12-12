import SwiftUI
import UIKit

// Zuper status colour families (Blue, Green, Orange, Red, Indico) from iOS's system colours, in both variants since 4.0.0
// (decision C3, compared token by token on the guide's Colour comparison page):
//   Normal = the system colour (fills, icons, badges), Dark = the same hue shaded until text reads at 4.5:1 or more on the
//   Light tint (A1), Light = the system colour at 15 % (tinted backgrounds), Hover / Active = darker steps.
// They adapt to dark mode and Increase Contrast. The 3.0.13 values stay in Colors.xcassets for reference only.
// `static var` (not `let`): the Storybook edits colours live.

enum StatusPalette {

    /// One family built from a system colour and its readable text colour.
    struct Family {
        let base: UIColor
        let text: UIColor

        var normal: UIColor { base }
        var normalHover: UIColor { Self.darker(base, by: 0.10) }
        var normalActive: UIColor { Self.darker(base, by: 0.20) }
        var dark: UIColor { text }
        var darkHover: UIColor { Self.stronger(text, by: 0.10) }
        var darkActive: UIColor { Self.stronger(text, by: 0.20) }
        var light: UIColor { base.withAlphaComponent(0.15) }
        var lightHover: UIColor { base.withAlphaComponent(0.22) }
        var lightActive: UIColor { base.withAlphaComponent(0.30) }

        /// Pressed fills get darker in both appearances.
        static func darker(_ color: UIColor, by amount: CGFloat) -> UIColor {
            UIColor { color.resolvedColor(with: $0).mixed(with: .black, by: amount) }
        }

        /// Pressed text gets more contrast: darker in light mode, lighter in dark mode.
        static func stronger(_ color: UIColor, by amount: CGFloat) -> UIColor {
            UIColor { traits in
                color.resolvedColor(with: traits).mixed(with: traits.userInterfaceStyle == .dark ? .white : .black, by: amount)
            }
        }
    }

    /// The default-look tint: the 3.0.13 asset in light mode, the 4.0 system tint in dark mode (C5).
    static func lightTint(zuper name: String, dark: UIColor) -> UIColor {
        let zuper = UIColor.fromResource(named: name)
        return UIColor { $0.userInterfaceStyle == .dark ? dark.resolvedColor(with: $0) : zuper.resolvedColor(with: $0) }
    }

    static let blue = Family(base: .systemBlue, text: Status.info.nativeTintedTextColor)
    static let green = Family(base: .systemGreen, text: Status.success.nativeTintedTextColor)
    static let orange = Family(base: .systemOrange, text: Status.warning.nativeTintedTextColor)
    static let red = Family(base: .systemRed, text: Status.critical.nativeTintedTextColor)
    /// Indigo text: 12 % darker (10 % lighter in dark mode) reads at 4.5:1 on its 15 % tint (computed on iOS 27.2).
    static let indico = Family(base: .systemIndigo, text: UIColor { traits in
        let base = UIColor.systemIndigo.resolvedColor(with: traits)
        return traits.userInterfaceStyle == .dark ? base.mixed(with: .white, by: 0.10) : base.mixed(with: .black, by: 0.12)
    })
}

public extension UIColor {
    // Light tints (boxes, badge backgrounds) use the 3.0.13 value in light mode (4.0.4, C5, IOS-5119): the system colour at
    // 15 % turned yellow warnings orange and made red boxes heavier. Light Hover (Alert borders, Badge outlines, subtle
    // button fills) does the same. Dark mode and the pressed (Active) steps keep the 4.0 system tints,
    // which the 4.0 text shades read on at 4.5:1 (BadgeContrastTests). Native uses the system colours directly.

    // MARK: - Blue
    static var blueNormal = StatusPalette.blue.normal
    static var blueNormalHover = StatusPalette.blue.normalHover
    static var blueNormalActive = StatusPalette.blue.normalActive
    static var blueDark = StatusPalette.blue.dark
    static var blueDarkHover = StatusPalette.blue.darkHover
    static var blueDarkActive = StatusPalette.blue.darkActive
    static var blueLight: UIColor = StatusPalette.lightTint(zuper: "Blue Light", dark: StatusPalette.blue.light)
    static var blueLightHover: UIColor = StatusPalette.lightTint(zuper: "Blue Light Hover", dark: StatusPalette.blue.lightHover)
    static var blueLightActive = StatusPalette.blue.lightActive

    // MARK: - Green
    static var greenNormal = StatusPalette.green.normal
    static var greenNormalHover = StatusPalette.green.normalHover
    static var greenNormalActive = StatusPalette.green.normalActive
    static var greenDark = StatusPalette.green.dark
    static var greenDarkHover = StatusPalette.green.darkHover
    static var greenDarkActive = StatusPalette.green.darkActive
    static var greenLight: UIColor = StatusPalette.lightTint(zuper: "Green Light", dark: StatusPalette.green.light)
    static var greenLightHover: UIColor = StatusPalette.lightTint(zuper: "Green Light Hover", dark: StatusPalette.green.lightHover)
    static var greenLightActive = StatusPalette.green.lightActive

    // MARK: - Orange
    static var orangeNormal = StatusPalette.orange.normal
    static var orangeNormalHover = StatusPalette.orange.normalHover
    static var orangeNormalActive = StatusPalette.orange.normalActive
    static var orangeDark = StatusPalette.orange.dark
    static var orangeDarkHover = StatusPalette.orange.darkHover
    static var orangeDarkActive = StatusPalette.orange.darkActive
    static var orangeLight: UIColor = StatusPalette.lightTint(zuper: "Orange Light", dark: StatusPalette.orange.light)
    static var orangeLightHover: UIColor = StatusPalette.lightTint(zuper: "Orange Light Hover", dark: StatusPalette.orange.lightHover)
    static var orangeLightActive = StatusPalette.orange.lightActive

    // MARK: - Red
    static var redNormal = StatusPalette.red.normal
    static var redNormalHover = StatusPalette.red.normalHover
    static var redNormalActive = StatusPalette.red.normalActive
    static var redDark = StatusPalette.red.dark
    static var redDarkHover = StatusPalette.red.darkHover
    static var redDarkActive = StatusPalette.red.darkActive
    static var redLight: UIColor = StatusPalette.lightTint(zuper: "Red Light", dark: StatusPalette.red.light)
    static var redLightHover: UIColor = StatusPalette.lightTint(zuper: "Red Light Hover", dark: StatusPalette.red.lightHover)
    static var redLightActive = StatusPalette.red.lightActive

    // MARK: - Indico
    static var indicoNormal = StatusPalette.indico.normal
    static var indicoNormalHover = StatusPalette.indico.normalHover
    static var indicoDark = StatusPalette.indico.dark
    static var indicoDarkHover = StatusPalette.indico.darkHover
    static var indicoLight: UIColor = StatusPalette.lightTint(zuper: "Indico Light", dark: StatusPalette.indico.light)
    static var indicoLightHover: UIColor = StatusPalette.lightTint(zuper: "Indico Light Hover", dark: StatusPalette.indico.lightHover)
    static var indicoLightActive = StatusPalette.indico.lightActive
}

public extension Color {

    // MARK: - Blue
    static var blueNormal = Color(uiColor: .blueNormal)
    static var blueNormalHover = Color(uiColor: .blueNormalHover)
    static var blueNormalActive = Color(uiColor: .blueNormalActive)
    static var blueDark = Color(uiColor: .blueDark)
    static var blueDarkHover = Color(uiColor: .blueDarkHover)
    static var blueDarkActive = Color(uiColor: .blueDarkActive)
    static var blueLight = Color(uiColor: .blueLight)
    static var blueLightHover = Color(uiColor: .blueLightHover)
    static var blueLightActive = Color(uiColor: .blueLightActive)

    // MARK: - Green
    static var greenNormal = Color(uiColor: .greenNormal)
    static var greenNormalHover = Color(uiColor: .greenNormalHover)
    static var greenNormalActive = Color(uiColor: .greenNormalActive)
    static var greenDark = Color(uiColor: .greenDark)
    static var greenDarkHover = Color(uiColor: .greenDarkHover)
    static var greenDarkActive = Color(uiColor: .greenDarkActive)
    static var greenLight = Color(uiColor: .greenLight)
    static var greenLightHover = Color(uiColor: .greenLightHover)
    static var greenLightActive = Color(uiColor: .greenLightActive)

    // MARK: - Orange
    static var orangeNormal = Color(uiColor: .orangeNormal)
    static var orangeNormalHover = Color(uiColor: .orangeNormalHover)
    static var orangeNormalActive = Color(uiColor: .orangeNormalActive)
    static var orangeDark = Color(uiColor: .orangeDark)
    static var orangeDarkHover = Color(uiColor: .orangeDarkHover)
    static var orangeDarkActive = Color(uiColor: .orangeDarkActive)
    static var orangeLight = Color(uiColor: .orangeLight)
    static var orangeLightHover = Color(uiColor: .orangeLightHover)
    static var orangeLightActive = Color(uiColor: .orangeLightActive)

    // MARK: - Red
    static var redNormal = Color(uiColor: .redNormal)
    static var redNormalHover = Color(uiColor: .redNormalHover)
    static var redNormalActive = Color(uiColor: .redNormalActive)
    static var redDark = Color(uiColor: .redDark)
    static var redDarkHover = Color(uiColor: .redDarkHover)
    static var redDarkActive = Color(uiColor: .redDarkActive)
    static var redLight = Color(uiColor: .redLight)
    static var redLightHover = Color(uiColor: .redLightHover)
    static var redLightActive = Color(uiColor: .redLightActive)

    // MARK: - Indico
    static var indicoNormal = Color(uiColor: .indicoNormal)
    static var indicoNormalHover = Color(uiColor: .indicoNormalHover)
    static var indicoDark = Color(uiColor: .indicoDark)
    static var indicoDarkHover = Color(uiColor: .indicoDarkHover)
    static var indicoLight = Color(uiColor: .indicoLight)
    static var indicoLightHover = Color(uiColor: .indicoLightHover)
    static var indicoLightActive = Color(uiColor: .indicoLightActive)
}
