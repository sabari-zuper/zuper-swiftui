import SnapshotTesting
import SwiftUI
import XCTest
@testable import Zuper

/// Renders every component's own preview states (`<Component>Previews.snapshot`) in light, dark and an
/// accessibility text size, once per variant. Images live in `__Snapshots__/iOS<major>/<variant>/`.
///
/// - `SNAPSHOT_RECORD=1` re-records everything (only for an intended visual change).
/// - Otherwise each image must match the recorded one pixel for pixel.
///
/// Pass the variable to the test runner with the `TEST_RUNNER_` prefix:
/// `TEST_RUNNER_SNAPSHOT_RECORD=1 xcodebuild test …`
final class GalleryTests: XCTestCase {

    func test_Alert() { gallery(AlertPreviews.snapshot) }
    func test_Alert_inline() { gallery(AlertPreviews.inlineSnapshot) }
    func test_Alert_two_actions() { gallery(AlertPreviews.twoActionSnapshot) }
    func test_Badge() { gallery(BadgePreviews.snapshot) }
    func test_BadgeList() { gallery(BadgeListPreviews.snapshot) }
    func test_Button() { gallery(ButtonPreviews.snapshot) }
    func test_Button_menu() { gallery(ButtonPreviews.menuSnapshot) }
    func test_ButtonLink() { gallery(ButtonLinkPreviews.snapshot) }
    func test_ButtonLink_weights() { gallery(ButtonLinkPreviews.weights) }
    func test_Card() { gallery(CardPreviews.snapshot) }
    func test_Card_additions() { gallery(CardPreviews.additions) }
    func test_Checkbox() { gallery(CheckboxPreviews.snapshot) }
    func test_Collapse() { gallery(CollapsePreviews.snapshot) }
    func test_Dialog() { gallery(DialogPreviews.snapshot) }
    func test_DropDown() { gallery(DropDownPreviews.snapshot) }
    func test_DropDown_additions() { gallery(DropDownPreviews.additions) }
    func test_EmptyState() { gallery(EmptyStatePreviews.snapshot) }
    func test_Heading() { gallery(HeadingPreviews.snapshot) }
    func test_Icon() { gallery(IconPreviews.snapshot) }
    func test_Illustration() { gallery(IllustrationPreviews.snapshot) }
    func test_InputField() { gallery(InputFieldPreviews.snapshot) }
    func test_InputField_additions() { gallery(InputFieldPreviews.additions) }
    func test_KeyValue() { gallery(KeyValuePreviews.snapshot) }
    func test_KeyValue_additions() { gallery(KeyValuePreviews.additions) }
    func test_ListChoice() { gallery(ListChoicePreviews.snapshot) }
    func test_ListChoice_tiles() { gallery(ListChoicePreviews.tiles) }
    func test_ListChoice_headerInsets() { gallery(ListChoicePreviews.headerInsets) }
    func test_NotificationBadge() { gallery(NotificationBadgePreviews.snapshot) }
    func test_Progress() { gallery(ProgressPreviews.previews) }
    func test_Radio() { gallery(RadioPreviews.snapshot) }
    func test_Separator() { gallery(SeparatorPreviews.snapshot) }
    func test_Skeleton() { gallery(SkeletonPreviews.snapshot) }
    func test_Switch() { gallery(SwitchPreviews.snapshot) }
    func test_Text() { gallery(TextGallery()) }
    func test_Timeline() { gallery(TimelinePreviews.snapshot) }
    func test_Toast() { gallery(ToastPreviews.snapshot) }
    func test_ZText() { gallery(TextPreviews.snapshot) }
}

// MARK: - Harness

private extension GalleryTests {

    enum Mode: String, CaseIterable {
        case light, dark, accessibility

        var traits: UITraitCollection {
            switch self {
            case .light: return UITraitCollection(userInterfaceStyle: .light)
            case .dark: return UITraitCollection(userInterfaceStyle: .dark)
            case .accessibility:
                return UITraitCollection(traitsFrom: [
                    UITraitCollection(userInterfaceStyle: .light),
                    UITraitCollection(preferredContentSizeCategory: .accessibilityExtraLarge)
                ])
            }
        }
    }

    /// iPhone 17 Pro (iOS 26) is 402 pt wide, iPhone SE (iOS 17) 375 pt.
    var width: CGFloat { ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26 ? 402 : 375 }

    /// `SNAPSHOT_RECORD=1` re-records every variant; `SNAPSHOT_RECORD_NATIVE=1` only `.native`, so the
    /// `.zuper` images (recorded on 3.0.13) keep proving the default look is unchanged.
    func isRecording(_ variant: ZuperVariant) -> Bool {
        let env = ProcessInfo.processInfo.environment
        return env["SNAPSHOT_RECORD"] == "1" || (variant == .native && env["SNAPSHOT_RECORD_NATIVE"] == "1")
    }

    func directory(variant: String, file: StaticString) -> String {
        let os = "iOS\(ProcessInfo.processInfo.operatingSystemVersion.majorVersion)"
        return URL(fileURLWithPath: "\(file)")
            .deletingLastPathComponent()
            .appendingPathComponent("__Snapshots__/\(os)/\(variant)")
            .path
    }

    func gallery<V: View>(_ content: V, file: StaticString = #filePath, testName: String = #function, line: UInt = #line) {
        for variant in ZuperVariant.allCases {
        for mode in Mode.allCases {
            // Text size is also set on the SwiftUI side: the image is measured before the UIKit trait
            // applies, so a trait alone gives an accessibility image clipped to the light height.
            let view = content
                .zuperVariant(variant)
                .dynamicTypeSize(mode == .accessibility ? .accessibility3 : .large)
                .frame(width: width)
                .fixedSize(horizontal: false, vertical: true)
                .background(Color(uiColor: .systemGroupedBackground))
            let failure = verifySnapshot(
                matching: view,
                as: .image(layout: .sizeThatFits, traits: mode.traits),
                named: mode.rawValue,
                record: isRecording(variant),
                snapshotDirectory: directory(variant: "\(variant)", file: file),
                file: file,
                testName: String(testName.dropLast(2)),
                line: line
            )
            // A case added in 4.0.0 has no reference yet: snapshot-testing records it on first run.
            if let failure, !isRecording(variant), !failure.contains("No reference was found") {
                XCTFail("[\(variant) \(mode.rawValue)] \(failure)", file: file, line: line)
            }
        }
        }
    }
}

/// `Text` has no preview of its own: every size in every colour.
private struct TextGallery: View {
    private let sizes: [TextSize] = [.largeTitle, .title, .title2, .title3, .headline, .body, .callout,
                                     .subheadline, .footnote, .caption, .caption2]
    private let colors: [(String, TextColor)] = [("primary", .primary), ("secondary", .secondary),
                                                 ("tertiary", .tertiary)]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(sizes.enumerated()), id: \.offset) { _, size in
                HStack(spacing: 8) {
                    ForEach(colors, id: \.0) { name, color in
                        Text(name, size: size, color: color)
                    }
                }
            }
        }
        .padding()
    }
}
