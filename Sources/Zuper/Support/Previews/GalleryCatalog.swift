#if DEBUG
import SwiftUI

/// Every component's own preview states, by name, for the Gallery app and its Maestro flows
/// (`Gallery/`, IOS-4997). DEBUG only: never ships in a release build.
public enum GalleryCatalog {

    /// Component names, in the order the Gallery lists them.
    public static let names: [String] = [
        "Alert", "Badge", "BadgeList", "Button", "ButtonLink", "Card", "Checkbox", "Collapse", "Dialog",
        "DropDown", "EmptyState", "Heading", "HorizontalScroll", "Icon", "Illustration", "InputField",
        "KeyValue", "ListChoice", "NotificationBadge", "Progress", "Radio", "Separator", "Skeleton", "Switch",
        "Tabs", "Tag", "TextLink", "Tile", "TileGroup", "Timeline", "Toast", "ZText"
    ]

    /// The `snapshot` preview of `name` (the same states the snapshot gallery records).
    @MainActor @ViewBuilder
    public static func view(_ name: String) -> some View {
        switch name {
        case "Alert": AlertPreviews.snapshot
        case "Badge": BadgePreviews.snapshot
        case "BadgeList": BadgeListPreviews.snapshot
        case "Button": ButtonPreviews.snapshot
        case "ButtonLink": ButtonLinkPreviews.snapshot
        case "Card": CardPreviews.snapshot
        case "Checkbox": CheckboxPreviews.snapshot
        case "Collapse": CollapsePreviews.snapshot
        case "Dialog": DialogPreviews.snapshot
        case "DropDown": DropDownPreviews.snapshot
        case "EmptyState": EmptyStatePreviews.snapshot
        case "Heading": HeadingPreviews.snapshot
        case "HorizontalScroll": HorizontalScrollPreviews.snapshot
        case "Icon": IconPreviews.snapshot
        case "Illustration": IllustrationPreviews.snapshot
        case "InputField": InputFieldPreviews.snapshot
        case "KeyValue": KeyValuePreviews.snapshot
        case "ListChoice": ListChoicePreviews.snapshot
        case "NotificationBadge": NotificationBadgePreviews.snapshot
        case "Progress": ProgressPreviews.previews
        case "Radio": RadioPreviews.snapshot
        case "Separator": SeparatorPreviews.snapshot
        case "Skeleton": SkeletonPreviews.snapshot
        case "Switch": SwitchPreviews.snapshot
        case "Tabs": TabsPreviews.snapshot
        case "Tag": TagPreviews.snapshot
        case "TextLink": TextLinkPreviews.snapshot
        case "Tile": TilePreviews.snapshot
        case "TileGroup": TileGroupPreviews.snapshot
        case "Timeline": TimelinePreviews.snapshot
        case "Toast": ToastPreviews.snapshot
        case "ZText": TextPreviews.snapshot
        default: SwiftUI.Text("Unknown component \(name)")
        }
    }
}
#endif
