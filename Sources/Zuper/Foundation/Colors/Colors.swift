import SwiftUI

public extension Color {

    /// Zuper Ink Dark Hover color.
    /// Zuper Ink Light Active color.
    /// Zuper Ink Light Hover color.
    /// Zuper Ink Normal Active color.

    // MARK: - Product
    /// Zuper Product Dark color.
    static var productDark = Color("Product Dark", bundle: .current)
    /// Zuper Product Dark Active color.
    static var productDarkActive = Color("Product Dark Active", bundle: .current)
    /// Zuper Product Dark Hover color.
    static var productDarkHover = Color("Product Dark Hover", bundle: .current)
    /// Zuper Product Darker color.
    static var productDarker = Color("Product Darker", bundle: .current)
    /// Zuper Product Light color.
    static var productLight = Color("Product Light", bundle: .current)
    /// Zuper Product Light Active color.
    static var productLightActive = Color("Product Light Active", bundle: .current)
    /// Zuper Product Light Hover color.
    static var productLightHover = Color("Product Light Hover", bundle: .current)
    /// Zuper Product Normal color.
    static var productNormal = Color("Product Normal", bundle: .current)
    /// Zuper Product Normal Active color.
    static var productNormalActive = Color("Product Normal Active", bundle: .current)
    /// Zuper Product Normal Hover color.
    static var productNormalHover = Color("Product Normal Hover", bundle: .current)

    

    

    // MARK: - Apple HIG Semantic Aliases

    // MARK: Text Colors (similar to Apple's label hierarchy)

    /// Primary text color - Use for main content and titles.
    /// Maps to Apple HIG's `.label` semantic color.
    static var textPrimary: Color { .inkDark }

    /// Secondary text color - Use for subtitles and supporting text.
    /// Maps to Apple HIG's `.secondaryLabel` semantic color.
    static var textSecondary: Color { .inkNormal }

    /// Tertiary text color - Use for placeholder text and disabled states.
    /// Maps to Apple HIG's `.tertiaryLabel` semantic color.
    static var textTertiary: Color { .inkLight }

    /// Inverse text color - Use for text on dark backgrounds.
    static var textInverse: Color { .whiteNormal }

    // MARK: Background Colors (similar to Apple's systemBackground hierarchy)

    /// Primary background color - Main screen background.
    /// Maps to Apple HIG's `.systemBackground` semantic color.
    static var backgroundPrimary: Color { .whiteNormal }

    /// Secondary background color - Cards, grouped content.
    /// Maps to Apple HIG's `.secondarySystemBackground` semantic color.
    static var backgroundSecondary: Color { .cloudLight }

    /// Tertiary background color - Nested groups, inset content.
    /// Maps to Apple HIG's `.tertiarySystemBackground` semantic color.
    static var backgroundTertiary: Color { .cloudNormal }

    // MARK: Separator Colors

    /// Standard separator color for dividers and borders.
    /// Maps to Apple HIG's `.separator` semantic color.
    static var separator: Color { .cloudNormal }

    /// Opaque separator color for non-transparent dividers.
    /// Maps to Apple HIG's `.opaqueSeparator` semantic color.
    static var separatorOpaque: Color { .cloudDark }

    // MARK: Fill Colors (for UI elements)

    /// Primary fill color for filled UI elements.
    static var fillPrimary: Color { .cloudLight }

    /// Secondary fill color for subtle fills.
    static var fillSecondary: Color { .cloudNormal }

    // MARK: - iOS System Fill Colors (iOS 26+)
    // These are semantic colors that automatically adapt to light/dark mode
    // and are designed for filling shapes and UI elements like cards.

    /// Thin overlay fill - Use for subtle card backgrounds.
    /// Equivalent to Apple's `Color(uiColor: .systemFill)`.
    static var systemFill: Color { Color(uiColor: .systemFill) }

    /// Medium overlay fill - Use for secondary card backgrounds.
    /// Equivalent to Apple's `Color(uiColor: .secondarySystemFill)`.
    static var secondarySystemFill: Color { Color(uiColor: .secondarySystemFill) }

    /// Thick overlay fill - Use for tertiary card backgrounds.
    /// Equivalent to Apple's `Color(uiColor: .tertiarySystemFill)`.
    static var tertiarySystemFill: Color { Color(uiColor: .tertiarySystemFill) }

    /// Thickest overlay fill - Use for quaternary card backgrounds.
    /// Equivalent to Apple's `Color(uiColor: .quaternarySystemFill)`.
    static var quaternarySystemFill: Color { Color(uiColor: .quaternarySystemFill) }

    // MARK: - iOS System Grouped Background Colors (iOS 26+)
    // Use these for cards in grouped/inset list contexts.

    /// Primary grouped background - Main background for grouped content.
    static var systemGroupedBackground: Color { Color(uiColor: .systemGroupedBackground) }

    /// Secondary grouped background - Card/section background in grouped lists.
    static var secondarySystemGroupedBackground: Color { Color(uiColor: .secondarySystemGroupedBackground) }

    /// Tertiary grouped background - Nested content in grouped lists.
    static var tertiarySystemGroupedBackground: Color { Color(uiColor: .tertiarySystemGroupedBackground) }

    // MARK: Status Colors (semantic meaning)

    /// Success color - Use for success states, confirmations.
    /// Maps to Apple HIG's `.systemGreen`.
    static var statusSuccess: Color { .greenNormal }

    /// Success background - Light background for success states.
    static var statusSuccessBackground: Color { .greenLight }

    /// Warning color - Use for warnings, caution states.
    /// Maps to Apple HIG's `.systemOrange`.
    static var statusWarning: Color { .orangeNormal }

    /// Warning background - Light background for warning states.
    static var statusWarningBackground: Color { .orangeLight }

    /// Error/Destructive color - Use for errors, destructive actions.
    /// Maps to Apple HIG's `.systemRed`.
    static var statusError: Color { .redNormal }

    /// Error background - Light background for error states.
    static var statusErrorBackground: Color { .redLight }

    /// Info color - Use for informational states.
    /// Maps to Apple HIG's `.systemBlue`.
    static var statusInfo: Color { .blueNormal }

    /// Info background - Light background for info states.
    static var statusInfoBackground: Color { .blueLight }

    // MARK: Interactive Colors

    /// Primary tint/accent color - Brand color for interactive elements.
    /// Maps to Apple HIG's `.tint` semantic color.
    static var tint: Color { .productNormal }

    /// Link color - Use for tappable text links.
    static var link: Color { .blueNormal }

    /// Disabled color - Use for disabled/inactive elements.
    static var disabled: Color { .cloudDark }
}
