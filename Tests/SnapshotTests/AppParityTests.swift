import SnapshotTesting
import SwiftUI
import XCTest
@testable import Zuper

/// IOS-4880: the app restyled two components because each lacked one option. These tests render the app's
/// workaround ("before", copied from Zuper-iOS) and the new option ("after") in the default look, light and dark.
///
/// - `SlotSchedulerComponents.swift` (technician row): `ListChoice` with `.padding(.horizontal, -.medium)` and a
///   hand-drawn circle → `headerInsets: .none` + the existing `.checkbox(isChecked:)`. The circle becomes the
///   library's square checkbox (the one intended change, decided on the ticket), so the insets are checked pixel
///   for pixel with the same checkbox on both sides, and the circle → square swap only keeps the row's size.
/// - `ScheduleCheckAvailabilityLink.swift`: a copy of `ButtonLink` drawn medium → `ButtonLink(weight: .medium)`,
///   pixel for pixel.
///
/// `PARITY_OUT=<folder>` (`TEST_RUNNER_PARITY_OUT` for xcodebuild) also writes each pair as PNGs.
final class AppParityTests: XCTestCase {

    private static let people: [(name: String, isChecked: Bool, isLocked: Bool)] = [
        ("Alex Morgan", true, false),
        ("Sam Lee", false, false),
        ("Jordan Fitzgerald-Ramirez Montgomery", true, false),
        ("Chris Park", true, true),
    ]

    /// `headerInsets: .none` puts everything where the negative padding did: same checkbox, same pixels.
    func test_technicianRow_headerInsets_matchesAppRow() {
        assertSamePixels(appRows(mark: .checkbox), newRows, name: "technician-row-insets")
    }

    /// Today's rows (hand-drawn circle) next to the new ones (square checkbox): the row keeps its size, only the
    /// mark changes. Writes `technician-row.*` for the ticket.
    func test_technicianRow_checkbox_keepsRowSize() {
        assertSameSize(appRows(mark: .circle), newRows, name: "technician-row")
    }

    private func appRows(mark: AppTechnicianRow.Mark) -> some View {
        VStack(spacing: 0) {
            ForEach(Self.people, id: \.name) {
                AppTechnicianRow(name: $0.name, isSelected: $0.isChecked, isLocked: $0.isLocked, mark: mark)
            }
        }
    }

    private var newRows: some View {
        VStack(spacing: 0) {
            ForEach(Self.people, id: \.name) {
                ListChoicePreviews.personRow($0.name, isChecked: $0.isChecked, isLocked: $0.isLocked)
            }
        }
    }

    func test_checkAvailability_weight_matchesAppLink() {
        let before = AppCheckAvailabilityLink()
        let after = ButtonLink("Check Availability", style: .text, colorStyle: .status(.info), weight: .medium)
            .fixedSize()
        assertSamePixels(before, after, name: "check-availability")
    }
}

// MARK: - The app's views as they are today (Zuper-iOS development, 2026-12-21)

/// `SlotSchedulerComponents.technicianRow` + `selectionMark`, with `SlotInitialsAvatar`'s circle (initials left out:
/// the same text in both rows). `mark: .checkbox` swaps the hand-drawn circle for the library checkbox, to check the
/// insets alone.
private struct AppTechnicianRow: View {
    enum Mark { case circle, checkbox }

    let name: String
    let isSelected: Bool
    let isLocked: Bool
    let mark: Mark

    var body: some View {
        ListChoice(
            disclosure: .none,
            showSeparator: false,
            showsPressHighlight: false,
            headerContent: {
                HStack(spacing: .xSmall) {
                    Circle()
                        .fill(Color.cloudLight)
                        .frame(width: 32, height: 32)
                    Text(name, size: .subheadline, color: .custom(.inkDark))
                        .lineLimit(1)
                    Spacer(minLength: .xSmall)
                    if isLocked {
                        Icon(content: .sfSymbol("lock.fill", color: .inkLight, weight: .regular), size: .compact)
                    } else if mark == .checkbox {
                        Checkbox(state: .normal, isChecked: isSelected)
                    } else {
                        selectionMark
                    }
                }
                .padding(.vertical, .xSmall)
                .padding(.horizontal, -.medium)
                .opacity(isLocked ? 0.6 : 1)
            }
        )
    }

    private var selectionMark: some View {
        Circle()
            .fill(isSelected ? Color.blueNormal : Color.clear)
            .frame(width: 22, height: 22)
            .overlay {
                Circle()
                    .strokeBorder(isSelected ? Color.blueNormal : Color.cloudDark, lineWidth: 1.5)
            }
            .overlay {
                if isSelected {
                    Icon(content: .sfSymbol("checkmark", color: .whiteNormal, weight: .bold), size: .compact)
                }
            }
    }
}

/// `ScheduleCheckAvailabilityLink`'s label (its 44 pt tap area is given back, so it takes no room).
private struct AppCheckAvailabilityLink: View {
    var body: some View {
        SwiftUI.Button(action: {}) {
            Text("Check Availability", size: .subheadline, color: .custom(.blueNormal), weight: .medium)
                .lineLimit(1)
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: false)
    }
}

// MARK: - Harness

private extension AppParityTests {

    func render<V: View>(_ view: V, style: UIUserInterfaceStyle) -> UIImage? {
        let strategy = Snapshotting<AnyView, UIImage>.image(
            layout: .sizeThatFits,
            traits: UITraitCollection(userInterfaceStyle: style)
        )
        let framed = AnyView(
            view
                .zuperVariant(.zuper)
                .frame(width: 402)
                .fixedSize(horizontal: false, vertical: true)
                .background(Color(uiColor: .systemGroupedBackground))
        )
        var image: UIImage?
        let done = expectation(description: "render")
        strategy.snapshot(framed).run { image = $0; done.fulfill() }
        wait(for: [done], timeout: 10)
        return image
    }

    func assertSamePixels<A: View, B: View>(_ before: A, _ after: B, name: String,
                                           file: StaticString = #filePath, line: UInt = #line) {
        compare(before, after, name: name, pixels: true, file: file, line: line)
    }

    func assertSameSize<A: View, B: View>(_ before: A, _ after: B, name: String,
                                         file: StaticString = #filePath, line: UInt = #line) {
        compare(before, after, name: name, pixels: false, file: file, line: line)
    }

    private func compare<A: View, B: View>(_ before: A, _ after: B, name: String, pixels: Bool,
                                           file: StaticString, line: UInt) {
        for (mode, style) in [("light", UIUserInterfaceStyle.light), ("dark", .dark)] {
            guard let old = render(before, style: style), let new = render(after, style: style),
                  let oldData = old.pngData(), let newData = new.pngData() else {
                XCTFail("[\(name) \(mode)] could not render", file: file, line: line)
                continue
            }
            if let folder = ProcessInfo.processInfo.environment["PARITY_OUT"] {
                let url = URL(fileURLWithPath: folder, isDirectory: true)
                try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                try? oldData.write(to: url.appendingPathComponent("\(name).\(mode).before.png"))
                try? newData.write(to: url.appendingPathComponent("\(name).\(mode).after.png"))
            }
            XCTAssertEqual(old.size, new.size, "[\(name) \(mode)] size", file: file, line: line)
            if pixels {
                XCTAssertTrue(oldData == newData, "[\(name) \(mode)] pixels differ", file: file, line: line)
            }
        }
    }
}
