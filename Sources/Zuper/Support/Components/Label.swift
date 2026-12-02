import SwiftUI

/// Label that prefixes text with icon of correct size, vertically aligned on `firstBaseline`.
///
/// Offers two horizontal alignments:
///  - `labelTextLeading`
///  - `labelIconCenter`
///
/// - Important: Using above alignments on horizontally expanding content will increase the container size.
public struct Label: View {

    public static let defaultSpacing: CGFloat = .xSmall
    
    let title: String
    let iconContent: Icon.Content
    let iconSize: Icon.Size?
    let style: Style
    let spacing: CGFloat

    public var body: some View {
        if isEmpty == false {
            HStack(alignment: .firstTextBaseline, spacing: spacing) {
                icon
                    .alignmentGuide(.labelIconCenter) { $0[HorizontalAlignment.center] }

                titleView
                    .alignmentGuide(.labelTextLeading) { $0[.leading] }
            }
        }
    }

    @ViewBuilder var icon: some View {
        if let color = style.color {
            iconView
                .foregroundColor(color)
        } else {
            iconView
        }
    }

    @ViewBuilder var iconView: some View {
        Icon(content: iconContent, size: iconSize ?? .label(style))
    }
    
    @ViewBuilder var titleView: some View {
        switch style {
            case .heading(let style, let color):
                Text(title, size: style.textSize, color: color?.textColor, weight: style.weight)
                    .accessibilityAddTraits(.isHeader)
            case .text(let size, let weight, let color, _, _, _):
                Text(
                    title,
                    size: size,
                    color: color,
                    weight: weight
                )
        }
    }
    
    var isEmpty: Bool {
        title.isEmpty && iconContent.isEmpty
    }
}

// MARK: - Inits
public extension Label {

    /// Creates Zuper Label component.
    init(
        _ title: String = "",
        icon: Icon.Content = .sfSymbol("", color: .clear),
        iconSize: Icon.Size? = nil,
        style: Style = .title4,
        spacing: CGFloat = Self.defaultSpacing
    ) {
        self.title = title
        self.iconContent = icon
        self.iconSize = iconSize
        self.style = style
        self.spacing = spacing
    }
}

// MARK: - Types
public extension Label {

    enum Style {

        case heading(_ style: Heading.Style = .title3, color: Heading.Color? = .inkDark)
        case text(
            _ size: TextSize = .subheadline,
            weight: Font.Weight = .regular,
            color: TextColor? = .inkDark,
            accentColor: UIColor = .inkDark,
            linkColor: TextLink.Color = .primary,
            linkAction: TextLink.Action = { _, _ in }
        )

        /// 34 pts - Large Title
        public static let display = Self.heading(.largeTitle)
        /// 22 pts - Title 2
        public static let displaySubtitle = Self.heading(.title2)
        /// 28 pts - Title
        public static let title1 = Self.heading(.title)
        /// 22 pts - Title 2
        public static let title2 = Self.heading(.title2)
        /// 17 pts - Headline
        public static let title3 = Self.heading(.headline)
        /// 17 pts - Headline
        public static let title4 = Self.heading(.headline)
        /// 17 pts - Headline
        public static let title5 = Self.heading(.headline)
        /// 17 pts - Headline
        public static let title6 = Self.heading(.headline)
        
        var size: CGFloat {
            switch self {
                case .heading(let style, _):            return style.size
                case .text(let size, _, _, _, _, _):    return size.value
            }
        }

        var textStyle: Font.TextStyle {
            switch self {
                case .heading(let style, _):            return style.textStyle
                case .text(let size, _, _, _, _, _):    return size.textStyle
            }
        }
        
        var iconSize: CGFloat {
            switch self {
                case .heading(let style, _):            return style.iconSize
                case .text(let size, _, _, _, _, _):    return size.iconSize
            }
        }
        
        var lineHeight: CGFloat {
            switch self {
                case .heading(let style, _):            return style.lineHeight
                case .text(let size, _, _, _, _, _):    return size.lineHeight
            }
        }
        
        var iconSpacing: CGFloat {
            .xxSmall
        }
        
        var color: Color? {
            switch self {
                case .heading(_ , let color):           return color?.value
                case .text(_, _, let color, _, _, _):   return color?.value
            }
        }
    }
}

// MARK: - Alignments
public extension HorizontalAlignment {
    
    static let labelIconCenter = HorizontalAlignment(LabelIconCenterAlignment.self)
    static let labelTextLeading = HorizontalAlignment(LabelTextLeadingAlignment.self)
    
    enum LabelIconCenterAlignment: AlignmentID {
        public static func defaultValue(in context: ViewDimensions) -> CGFloat {
            context[.leading]
        }
    }

    enum LabelTextLeadingAlignment: AlignmentID {
        public static func defaultValue(in context: ViewDimensions) -> CGFloat {
            context[.leading]
        }
    }
}

// MARK: - Previews
struct LabelPreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            snapshots
            snapshotLabelLayout
            snapshotStackLayout
            snapshotColorOverride
        }
        .previewLayout(.sizeThatFits)
    }

    @ViewBuilder static var snapshots: some View {
        VStack(alignment: .leading, spacing: .large) {

            // No content
            Label()
                .border(Color.inkLight)

            Label("Label")

            Label(icon: gridIcon)


            VStack(alignment: .leading, spacing: 0) {
                Text("leading alignment", size: .headline, weight: .semibold)
                Label("Label", icon: gridIcon, style: .title1)
                Label("Label", icon: gridIcon, style: .text(.small))
                Label("Label", icon: .sfSymbol("info.circle.fill"), style: .title1)
                Label("Label", icon: .sfSymbol("info.circle.fill"), style: .text(.small))
            }


            VStack(alignment: .labelTextLeading, spacing: 0) {
                Text("labelTextLeading alignment", size: .headline, weight: .semibold)
                Label("Label", icon: gridIcon, style: .title1)
                Label("Label", icon: gridIcon, style: .text(.small))
                Label("Label", icon: .sfSymbol("info.circle.fill"), style: .title1)
                Label("Label", icon: .sfSymbol("info.circle.fill"), style: .text(.small))
            }


            VStack(alignment: .labelIconCenter, spacing: 0) {
                Text("labelIconCenter alignment", size: .headline, weight: .semibold)
                Label("Label", icon: gridIcon, style: .title1)
                Label("Label", icon: gridIcon, style: .text(.small))
                Label("Label", icon: .sfSymbol("info.circle.fill"), style: .title1)
                Label("Label", icon: .sfSymbol("info.circle.fill"), style: .text(.small))
            }
        }
        .padding()
    }

    @ViewBuilder static var snapshotLabelLayout: some View {
        HStack(alignment: .firstTextBaseline, spacing: .xxSmall) {
            VStack(alignment: .leading, spacing: .xSmall) {
                Label("Label with long multiline text", icon: gridIcon, style: .title2)
                Text("Description very very very very verylong multiline text", color: .inkNormal)
                contentPlaceholder
            }
            Spacer()
            Badge("Trailing")
        }
        .frame(width: 200, alignment: .leading)
        .padding()
    }

    @ViewBuilder static var snapshotStackLayout: some View {
        HStack(alignment: .firstTextBaseline, spacing: .xSmall) {
            Icon(content: gridIcon, size: .label(.title2))

            VStack(alignment: .leading, spacing: .xSmall) {
                Text("Label with long multiline text", size: .title, weight: .bold)
                Text("Description very very very very verylong multiline text", color: .inkNormal)
                contentPlaceholder
            }

            Spacer()
            Badge("Trailing")
        }
        .frame(width: 200, alignment: .leading)
        .padding()
    }

    static var snapshotColorOverride: some View {
        VStack(alignment: .leading, spacing: .xxxSmall) {
            Label("Zuper Icon", icon: .sfSymbol("circle", color: .red), style: .heading(.title5, color: .none))
                .foregroundColor(.blueNormal)
                .border(Color.cloudLight)

            Label("SF Symbol", icon: .sfSymbol("info.circle.fill"), style: .heading(.title5, color: .none))
                .foregroundColor(.blueNormal)
                .border(Color.cloudLight)
        }
        .padding()
    }
}
