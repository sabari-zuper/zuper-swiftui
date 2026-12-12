import SwiftUI
import UIKit

// Zuper neutral colours (Ink, Icon, Cloud, White, Screen) from iOS's semantic colours, in both variants since 4.0.0
// (decision C4, compared token by token on the guide's Colour comparison page and on a real screen):
//   Ink Dark / Icon Primary = label; Ink Normal, Ink Light, Icon Secondary = the secondary label colour at 75 % (5.2:1 on
//   the card in light mode, where Apple's 60 % is 3.4:1); Cloud = system fills and greys; White = the card colour;
//   Screen = the grouped background. They adapt to dark mode and Increase Contrast. The 3.0.13 values stay in
//   Colors.xcassets for reference only. `static var`: the Storybook edits colours live.

enum NeutralPalette {
    /// Secondary text: iOS's secondary label colour, but at 75 % so small text reads at 4.5:1 or more in light mode.
    static let secondaryText = UIColor { traits in
        let base = UIColor.secondaryLabel.resolvedColor(with: traits)
        var alpha: CGFloat = 0
        base.getRed(nil, green: nil, blue: nil, alpha: &alpha)
        return base.withAlphaComponent(max(alpha, 0.75))   // Increase Contrast may already be stronger
    }
}

public extension UIColor {

    // MARK: - Ink
    static var inkDark: UIColor = .label
    static var inkDarkHover: UIColor = .label
    static var inkDarkActive: UIColor = .label
    static var inkNormal: UIColor = NeutralPalette.secondaryText
    static var inkNormalHover: UIColor = NeutralPalette.secondaryText
    static var inkNormalActive: UIColor = NeutralPalette.secondaryText
    static var inkLight: UIColor = NeutralPalette.secondaryText
    static var inkLightHover: UIColor = NeutralPalette.secondaryText
    static var inkLightActive: UIColor = NeutralPalette.secondaryText

    // MARK: - Icon
    static var iconPrimary: UIColor = .label
    static var iconSecondary: UIColor = NeutralPalette.secondaryText

    // MARK: - Cloud
    // 3.0.13 values (4.0.4, IOS-5119): the system greys made 1 pt lines and grey fills much darker on iOS 26 / 17.
    static var cloudLight: UIColor = fromResource(named: "Cloud Light")
    static var cloudLightHover: UIColor = fromResource(named: "Cloud Light Hover")
    static var cloudLightActive: UIColor = fromResource(named: "Cloud Light Active")
    static var cloudNormal: UIColor = fromResource(named: "Cloud Normal")
    static var cloudNormalHover: UIColor = fromResource(named: "Cloud Normal Hover")
    static var cloudNormalActive: UIColor = fromResource(named: "Cloud Normal Active")
    static var cloudDark: UIColor = fromResource(named: "Cloud Dark")
    static var cloudDarkHover: UIColor = fromResource(named: "Cloud Dark Hover")
    static var cloudDarkActive: UIColor = fromResource(named: "Cloud Dark Active")

    // MARK: - White
    static var whiteNormal: UIColor = .secondarySystemGroupedBackground
    static var whiteDarker: UIColor = .secondarySystemGroupedBackground
    static var whiteLighter: UIColor = .systemBackground
}

public extension Color {

    // MARK: - Ink
    static var inkDark = Color(uiColor: .inkDark)
    static var inkDarkHover = Color(uiColor: .inkDarkHover)
    static var inkDarkActive = Color(uiColor: .inkDarkActive)
    static var inkNormal = Color(uiColor: .inkNormal)
    static var inkNormalHover = Color(uiColor: .inkNormalHover)
    static var inkNormalActive = Color(uiColor: .inkNormalActive)
    static var inkLight = Color(uiColor: .inkLight)
    static var inkLightHover = Color(uiColor: .inkLightHover)
    static var inkLightActive = Color(uiColor: .inkLightActive)

    // MARK: - Icon
    static var iconPrimary = Color(uiColor: .iconPrimary)
    static var iconSecondary = Color(uiColor: .iconSecondary)

    // MARK: - Cloud
    static var cloudLight = Color(uiColor: .cloudLight)
    static var cloudLightHover = Color(uiColor: .cloudLightHover)
    static var cloudLightActive = Color(uiColor: .cloudLightActive)
    static var cloudNormal = Color(uiColor: .cloudNormal)
    static var cloudNormalHover = Color(uiColor: .cloudNormalHover)
    static var cloudNormalActive = Color(uiColor: .cloudNormalActive)
    static var cloudDark = Color(uiColor: .cloudDark)
    static var cloudDarkHover = Color(uiColor: .cloudDarkHover)
    static var cloudDarkActive = Color(uiColor: .cloudDarkActive)

    // MARK: - White
    static var whiteNormal = Color(uiColor: .whiteNormal)
    static var whiteDarker = Color(uiColor: .whiteDarker)
    static var whiteLighter = Color(uiColor: .whiteLighter)

    /// Zuper screen background: the grouped background (light grey, black in dark mode).
    static let screen = Color(uiColor: .systemGroupedBackground)
}
