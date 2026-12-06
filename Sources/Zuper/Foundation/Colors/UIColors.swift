import UIKit

// Zuper colour tokens from Colors.xcassets. The status families (Blue, Green, Orange, Red, Indico) are in StatusColors.swift.
public extension UIColor {

    // MARK: - Bundle
    /// Zuper Bundle Basic color.
    static var bundleBasic = fromResource(named: "Bundle Basic")
    /// Zuper Bundle Medium color.
    static var bundleMedium = fromResource(named: "Bundle Medium")

    // MARK: - Cloud
    /// Zuper Cloud Dark color.
    static var cloudDark = fromResource(named: "Cloud Dark")
    /// Zuper Cloud Dark Active color.
    static var cloudDarkActive = fromResource(named: "Cloud Dark Active")
    /// Zuper Cloud Dark Hover color.
    static var cloudDarkHover = fromResource(named: "Cloud Dark Hover")
    /// Zuper Cloud Light color.
    static var cloudLight = fromResource(named: "Cloud Light")
    /// Zuper Cloud Light Active color.
    static var cloudLightActive = fromResource(named: "Cloud Light Active")
    /// Zuper Cloud Light Hover color.
    static var cloudLightHover = fromResource(named: "Cloud Light Hover")
    /// Zuper Cloud Normal color.
    static var cloudNormal = fromResource(named: "Cloud Normal")
    /// Zuper Cloud Normal Active color.
    static var cloudNormalActive = fromResource(named: "Cloud Normal Active")
    /// Zuper Cloud Normal Hover color.
    static var cloudNormalHover = fromResource(named: "Cloud Normal Hover")

    // MARK: - Ink
    /// Zuper Ink Dark color.
    static var inkDark = fromResource(named: "Ink Dark")
    /// Zuper Ink Dark Active color.
    static var inkDarkActive = fromResource(named: "Ink Dark Active")
    /// Zuper Ink Dark Hover color.
    static var inkDarkHover = fromResource(named: "Ink Dark Hover")
    /// Zuper Ink Light color.
    static var inkLight = fromResource(named: "Ink Light")
    /// Zuper Ink Light Active color.
    static var inkLightActive = fromResource(named: "Ink Light Active")
    /// Zuper Ink Light Hover color.
    static var inkLightHover = fromResource(named: "Ink Light Hover")
    /// Zuper Ink Normal color.
    static var inkNormal = fromResource(named: "Ink Normal")
    /// Zuper Ink Normal Active color.
    static var inkNormalActive = fromResource(named: "Ink Normal Active")
    /// Zuper Ink Normal Hover color.
    static var inkNormalHover = fromResource(named: "Ink Normal Hover")

    // MARK: - Product
    /// Zuper Product Dark color.
    static var productDark = fromResource(named: "Product Dark")
    /// Zuper Product Dark Active color.
    static var productDarkActive = fromResource(named: "Product Dark Active")
    /// Zuper Product Dark Hover color.
    static var productDarkHover = fromResource(named: "Product Dark Hover")
    /// Zuper Product Light color.
    static var productLight = fromResource(named: "Product Light")
    /// Zuper Product Light Active color.
    static var productLightActive = fromResource(named: "Product Light Active")
    /// Zuper Product Light Hover color.
    static var productLightHover = fromResource(named: "Product Light Hover")
    /// Zuper Product Normal color.
    static var productNormal = fromResource(named: "Product Normal")
    /// Zuper Product Normal Active color.
    static var productNormalActive = fromResource(named: "Product Normal Active")
    /// Zuper Product Normal Hover color.
    static var productNormalHover = fromResource(named: "Product Normal Hover")

    

    // MARK: - White
    /// Zuper White color.
    static var whiteNormal = fromResource(named: "White")
    /// Zuper White Darker color.
    static var whiteDarker = fromResource(named: "White Darker")
    /// Zuper White Lighter color.
    static var whiteLighter = fromResource(named: "White Lighter")
    
    // MARK: - Icon
    /// Zuper Icon Primary color.
    static var iconPrimary = fromResource(named:"Icon Primary")
    /// Zuper Icon Primary color.
    static var iconSecondary = fromResource(named:"Icon Secondary")

    // MARK: - Apple HIG Semantic Aliases

    // MARK: Text Colors (similar to Apple's label hierarchy)

    /// Primary text color - Use for main content and titles.
    /// Maps to Apple HIG's `.label` semantic color.
    static var textPrimary: UIColor { .inkDark }

    /// Secondary text color - Use for subtitles and supporting text.
    /// Maps to Apple HIG's `.secondaryLabel` semantic color.
    static var textSecondary: UIColor { .inkNormal }

    /// Tertiary text color - Use for placeholder text and disabled states.
    /// Maps to Apple HIG's `.tertiaryLabel` semantic color.
    static var textTertiary: UIColor { .inkLight }

    /// Inverse text color - Use for text on dark backgrounds.
    static var textInverse: UIColor { .whiteNormal }

    // MARK: Background Colors (similar to Apple's systemBackground hierarchy)

    /// Primary background color - Main screen background.
    /// Maps to Apple HIG's `.systemBackground` semantic color.
    static var backgroundPrimary: UIColor { .whiteNormal }

    /// Secondary background color - Cards, grouped content.
    /// Maps to Apple HIG's `.secondarySystemBackground` semantic color.
    static var backgroundSecondary: UIColor { .cloudLight }

    /// Tertiary background color - Nested groups, inset content.
    /// Maps to Apple HIG's `.tertiarySystemBackground` semantic color.
    static var backgroundTertiary: UIColor { .cloudNormal }

    // MARK: Separator Colors

    /// Standard separator color for dividers and borders.
    /// Maps to Apple HIG's `.separator` semantic color.
    static var zupiSeparator: UIColor { .cloudNormal }

    /// Opaque separator color for non-transparent dividers.
    /// Maps to Apple HIG's `.opaqueSeparator` semantic color.
    static var separatorOpaque: UIColor { .cloudDark }

    // MARK: Fill Colors (for UI elements)

    /// Primary fill color for filled UI elements.
    static var fillPrimary: UIColor { .cloudLight }

    /// Secondary fill color for subtle fills.
    static var fillSecondary: UIColor { .cloudNormal }

    // MARK: Status Colors (semantic meaning)

    /// Success color - Use for success states, confirmations.
    /// Maps to Apple HIG's `.systemGreen`.
    static var statusSuccess: UIColor { .greenNormal }

    /// Success background - Light background for success states.
    static var statusSuccessBackground: UIColor { .greenLight }

    /// Warning color - Use for warnings, caution states.
    /// Maps to Apple HIG's `.systemOrange`.
    static var statusWarning: UIColor { .orangeNormal }

    /// Warning background - Light background for warning states.
    static var statusWarningBackground: UIColor { .orangeLight }

    /// Error/Destructive color - Use for errors, destructive actions.
    /// Maps to Apple HIG's `.systemRed`.
    static var statusError: UIColor { .redNormal }

    /// Error background - Light background for error states.
    static var statusErrorBackground: UIColor { .redLight }

    /// Info color - Use for informational states.
    /// Maps to Apple HIG's `.systemBlue`.
    static var statusInfo: UIColor { .blueNormal }

    /// Info background - Light background for info states.
    static var statusInfoBackground: UIColor { .blueLight }

    // MARK: Interactive Colors

    /// Primary tint/accent color - Brand color for interactive elements.
    /// Maps to Apple HIG's `.tint` semantic color.
    static var zupiTint: UIColor { .productNormal }

    /// Link color - Use for tappable text links.
    static var zupiLink: UIColor { .blueNormal }

    /// Disabled color - Use for disabled/inactive elements.
    static var zupiDisabled: UIColor { .cloudDark }
}
