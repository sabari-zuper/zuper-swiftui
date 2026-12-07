import SwiftUI

/// Presents a list of short details with added visual information.
///
/// The items in the list should all be static information, *not* actionable.
public struct BadgeList: View {

    public static let spacing: CGFloat = .xSmall

    let label: String
    let iconContent: Icon.Content
    let style: Style
    let labelColor: LabelColor
    let size: Size
    
    @Environment(\.zuperVariant) private var variant

    public var body: some View {
        if isEmpty == false, variant == .native {
            nativeBody
        } else if isEmpty == false {
            HStack(alignment: .firstTextBaseline, spacing: Self.spacing) {
                badgeOrEmptySpace
                    .foregroundColor(.init(style.iconColor))
                    .padding(.xSmall)
                    .background(badgeBackground)
                ZText(
                    label,
                    size: size.textSize,
                    color: .custom(labelColor.color),
                    accentColor: style.iconColor
                )
            }
        }
    }

    /// Native: Apple's `Label` (review 18/33): the symbol sized by the label's font in the status colour, no circle,
    /// system text colours. Measured against SwiftUI Label on iOS 27.2 / 26.5 / 17.5.
    private var nativeBody: some View {
        SwiftUI.Label {
            ZText(label, size: size.textSize, color: .custom(nativeLabelColor), accentColor: style.nativeIconColor)
        } icon: {
            nativeIcon
                .foregroundStyle(Color(uiColor: style.nativeIconColor))
        }
        // The Label's font sizes the symbol exactly as Apple's Label does (the title sets its own).
        .font(.system(size.textSize.textStyle))
        .labelStyle(ListRowLabelStyle(textStyle: size.textSize.textStyle))
    }

    @ViewBuilder private var nativeIcon: some View {
        switch iconContent {
        case .sfSymbol(let name, _, let weight):
            Image(systemName: name).fontWeight(weight)
        case .none:
            Image(systemName: "circle").hidden()
        default:
            Icon(content: iconContent, size: .text(size.textSize))
        }
    }

    /// Ink and Zuper blue become the label colours / system blue; any other custom colour is kept.
    private var nativeLabelColor: UIColor {
        switch labelColor {
        case .primary:                                       return .label
        case .secondary:                                     return .secondaryLabel
        case .custom(let color) where color == .blueNormal:  return .systemBlue
        case .custom(let color):                             return color
        }
    }

    @ViewBuilder var badgeOrEmptySpace: some View {
        if iconContent.isEmpty {
            Icon(content: .grid, size: .compact)
                .opacity(0)
        } else {
            Icon(content: iconContent, size: .compact)
        }
    }

    @ViewBuilder var badgeBackground: some View {
        if iconContent.isEmpty == false {
            style.backgroundColor
                .clipShape(Circle())
        }
    }

    var isEmpty: Bool {
        label.isEmpty && iconContent.isEmpty
    }

    var textLeadingPadding: CGFloat {
        iconContent.isEmpty ? (Icon.Size.compact.value + Self.spacing) : 0
    }
}

// MARK: - Inits
public extension BadgeList {

    /// Creates Zuper BadgeList component.
    init(
        _ label: String = "",
        icon: Icon.Content = .none,
        style: Style = .neutral,
        labelColor: LabelColor = .primary,
        size: Size = .normal
    ) {
        self.label = label
        self.iconContent = icon
        self.style = style
        self.labelColor = labelColor
        self.size = size
    }
}

// MARK: - Types
public extension BadgeList {

    enum Style: Equatable, Hashable {

        case neutral
        case status(_ status: Status)
        case custom(iconColor: UIColor, backgroundColor: SwiftUI.Color)

        public var backgroundColor: Color {
            switch self {
                case .neutral:                              return .cloudLight
                case .status(.info):                        return .blueLight
                case .status(.success):                     return .greenLight
                case .status(.warning):                     return .orangeLight
                case .status(.critical):                    return .redLight
                case .custom(_, let backgroundColor):       return backgroundColor
            }
        }

        /// Native icon colour: the system status colours (neutral: secondary label); custom kept.
        var nativeIconColor: UIColor {
            switch self {
                case .neutral:                              return .secondaryLabel
                case .status(let status):                   return status.nativeUIColor
                case .custom(let iconColor, _):             return iconColor
            }
        }

        public var iconColor: UIColor {
            switch self {
                case .neutral:                              return .inkNormal
                case .status(.info):                        return .blueNormal
                case .status(.success):                     return .greenNormal
                case .status(.warning):                     return .orangeNormal
                case .status(.critical):                    return .redNormal
                case .custom(let iconColor, _):             return iconColor
            }
        }
    }

    enum LabelColor {
        case primary
        case secondary
        case custom(_ color: UIColor)

        var color: UIColor {
            switch self {
                case .primary:              return .inkDark
                case .secondary:            return .inkNormal
                case .custom(let color):    return color
            }
        }
    }

    enum Size {
        case small
        case normal
        case custom(_ size: TextSize)

        var textSize: TextSize {
            switch self {
                case .small:                return .caption
                case .normal:               return .subheadline
                case .custom(let size):     return size
            }
        }
    }
}

// MARK: - Previews
struct BadgeListPreviews: PreviewProvider {

    static let label = "This is simple BadgeList item"
    static let longLabel = "This is simple Neutral BadgeList item with <u>very long</u> and <strong>formatted</strong> multiline content with a <a href=\".\">TextLink</a>"

    static var previews: some View {
        PreviewWrapper {
            standalone
            standaloneSmallSecondary
            storybook
            storybookMix
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }

    static var standalone: some View {
        VStack(alignment: .leading, spacing: 0) {
            BadgeList("Neutral BadgeList df, sd f dsnf kds fk kds f dsk fk sdkf ksd fk dsk fkds kf kds fk dskf fk wekj fkew efn ew fk ewkjf kew fk ewkjjf kjjew fk wekf kjewje kj ewfk ewk fkew fk ewkf kwe fk wekf f jlwe fk wefk ", icon: .grid, style: .status(.info))
            BadgeList()   // EmptyView
            BadgeList("") // EmptyView
        }
    }

    static var standaloneSmallSecondary: some View {
        VStack {
            BadgeList("Neutral BadgeList", icon: .grid, labelColor: .secondary, size: .custom(.subheadline))
            BadgeList("Neutral BadgeList", icon: .grid, labelColor: .secondary, size: .custom(.subheadline))
            BadgeList("Neutral BadgeList", icon: .grid, labelColor: .secondary, size: .custom(.subheadline))
            BadgeList("Neutral BadgeList", icon: .grid, style :.status(.info), labelColor: .custom(.blueNormal), size: .custom(.subheadline))
        }
    }

    static var storybook: some View {
        VStack(alignment: .leading, spacing: .xxLarge) {
            VStack(alignment: .leading, spacing: .medium) {
                BadgeList(longLabel, icon: .grid)
                BadgeList(label, icon: .infoCircle, style: .status(.info))
                BadgeList(label, icon: .checkCircle, style: .status(.success))
                BadgeList(label, icon: .alertCircle, style: .status(.warning))
                BadgeList(label, icon: .alertCircle, style: .status(.critical))
            }
            VStack(alignment: .leading, spacing: .medium) {
                BadgeList(longLabel, icon: .grid, labelColor: .secondary, size: .small)
                BadgeList(label, icon: .infoCircle, style: .status(.info), labelColor: .secondary, size: .small)
                BadgeList(label, icon: .checkCircle, style: .status(.success), labelColor: .secondary, size: .small)
                BadgeList(label, icon: .alertCircle, style: .status(.warning), labelColor: .secondary, size: .small)
                BadgeList(label, icon: .alertCircle, style: .status(.critical), labelColor: .secondary, size: .small)
            }
        }
    }

    static var storybookMix: some View {
        VStack(alignment: .leading, spacing: .medium) {
            BadgeList("This is simple <ref>BadgeList</ref> item with <strong>SF Symbol</strong>", icon: .sfSymbol("info.circle.fill"), style: .status(.info))
            BadgeList("This is <ref>BadgeList</ref> item with no icon and custom color", labelColor: .custom(.blueDark))
        }
    }

    static var snapshot: some View {
        storybook
            .padding(.medium)
    }
}

struct BadgeListDynamicTypePreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            content
                .environment(\.sizeCategory, .extraSmall)
                .previewDisplayName("Dynamic Type - XS")

            content
                .environment(\.sizeCategory, .accessibilityExtraLarge)
                .previewDisplayName("Dynamic Type - XL")
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }

    @ViewBuilder static var content: some View {
        BadgeListPreviews.standalone
    }
}

/// A `Label` as a List row draws it (review 18/33, measured on 27.2 / 26.5 / 17.5 for .subheadline): the symbol at
/// large image scale centred in a fixed icon column (21.3 pt on iOS 26+, 25.3 pt before), the title 18.4 pt after it;
/// both scale with Dynamic Type. Outside a List a plain Label is tighter, and BadgeList lives in Cards.
/// ponytail: measured constants; re-check with scripts/audit-capture.sh <sim> BL on new iOS versions.
private struct ListRowLabelStyle: LabelStyle {
    let textStyle: Font.TextStyle

    func makeBody(configuration: Configuration) -> some View {
        let metrics = UIFontMetrics(forTextStyle: textStyle.uiKitStyle)
        let column: CGFloat
        if #available(iOS 26, *) { column = 21.3 } else { column = 25.3 }
        return HStack(alignment: .firstTextBaseline, spacing: metrics.scaledValue(for: 18.4)) {
            configuration.icon
                .imageScale(.large)
                .frame(width: metrics.scaledValue(for: column))
            configuration.title
        }
    }
}

private extension Font.TextStyle {
    var uiKitStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle:   return .largeTitle
        case .title:        return .title1
        case .title2:       return .title2
        case .title3:       return .title3
        case .headline:     return .headline
        case .subheadline:  return .subheadline
        case .callout:      return .callout
        case .footnote:     return .footnote
        case .caption:      return .caption1
        case .caption2:     return .caption2
        default:            return .body
        }
    }
}
