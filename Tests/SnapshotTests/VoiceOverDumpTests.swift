import SwiftUI
import UIKit
import XCTest
@testable import Zuper

/// What VoiceOver announces for each native component (device checklist §2, F23): renders the view in a window and walks
/// the accessibility tree the way VoiceOver does (label, value, traits, hint), printing `VO|` lines.
/// Run: xcodebuild test -scheme Zuper-Package -destination '…' -only-testing:SnapshotTests/VoiceOverDumpTests
@MainActor
final class VoiceOverDumpTests: XCTestCase {

    private func spoken(_ view: some View, name: String) -> [String] {
        let host = UIHostingController(rootView: view.zuperVariant(.native).frame(width: 402))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 900))
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))

        var lines: [String] = []
        func traits(_ t: UIAccessibilityTraits) -> [String] {
            var out: [String] = []
            if t.contains(.button) { out.append("button") }
            if t.contains(.header) { out.append("heading") }
            if t.contains(.selected) { out.append("selected") }
            if t.contains(.link) { out.append("link") }
            if t.contains(.staticText) { out.append("text") }
            if t.contains(.image) { out.append("image") }
            if t.contains(.notEnabled) { out.append("dimmed") }
            if t.contains(.adjustable) { out.append("adjustable") }
            if t.rawValue & (1 << 53) != 0 { out.append("switch") }   // private toggle trait, read as "switch"
            return out
        }
        func walk(_ object: NSObject, depth: Int) {
            guard depth < 40 else { return }
            if object.isAccessibilityElement {
                let parts = [object.accessibilityLabel, object.accessibilityValue].compactMap { $0 }.filter { !$0.isEmpty }
                var extra: [String] = []
                if #available(iOS 18, *) {
                    switch object.accessibilityExpandedStatus {
                    case .expanded: extra.append("expanded")
                    case .collapsed: extra.append("collapsed")
                    default: break
                    }
                }
                if object is UITextField || object is UITextView { extra.append("text field") }
                var line = (parts + traits(object.accessibilityTraits) + extra).joined(separator: ", ")
                if let hint = object.accessibilityHint, !hint.isEmpty { line += "  [hint: \(hint)]" }
                if !line.isEmpty { lines.append(line) }
                return
            }
            if let elements = object.accessibilityElements as? [NSObject], !elements.isEmpty {
                elements.forEach { walk($0, depth: depth + 1) }
                return
            }
            let count = object.accessibilityElementCount()
            if count != NSNotFound, count > 0 {
                for i in 0..<count { if let e = object.accessibilityElement(at: i) as? NSObject { walk(e, depth: depth + 1) } }
                return
            }
            if let view = object as? UIView { view.subviews.forEach { walk($0, depth: depth + 1) } }
        }
        walk(host.view, depth: 0)
        lines.forEach { print("VO|\(name)|\($0)") }
        window.isHidden = true
        return lines
    }

    func test_dumpVoiceOver() {
        _ = spoken(Card(header: "Settings", footer: "") {
            ListChoice("General", showSeparator: true)
            ListChoice("Accessibility", description: "Text size, VoiceOver", showSeparator: true)
            ListChoice("Notifications", disclosure: .radio(isChecked: true), showSeparator: false)
        }, name: "ListChoice + Card header")
        _ = spoken(Collapse("Site Survey", isExpanded: .constant(false)) { SwiftUI.Text("child") }, name: "Collapse (collapsed)")
        _ = spoken(Collapse("Site Survey", isExpanded: .constant(true)) { SwiftUI.Text("child") }, name: "Collapse (expanded)")
        _ = spoken(Card(header: "Contact", footer: "") {
            InputField("Email", value: .constant("priya@"), placeholder: "name@company.com", message: .error("Enter a valid email address."))
        }, name: "InputField")
        _ = spoken(DropDown("Priority", value: "High"), name: "DropDown")
        _ = spoken(Switch(isOn: .constant(true), accessibilityLabel: "Airplane Mode"), name: "Switch")
        _ = spoken(Checkbox("Save card for future payments", isChecked: true), name: "Checkbox")
        _ = spoken(Radio("All day", isChecked: true), name: "Radio")
        _ = spoken(Progress(0.45), name: "Progress")
        _ = spoken(Zuper.Alert("Payment pending", description: "A previous payment is still processing.",
                               icon: .sfSymbol("xmark.octagon.fill"), buttons: .primaryAndSecondary("Retry", "Cancel"), status: .critical),
                   name: "Alert")
        _ = spoken(Dialog(title: "Allow notifications?", description: "Get alerts for new jobs.",
                          buttons: .primaryAndSecondary(Zuper.Button.Content("Allow"), "Not Now")), name: "Dialog")
        _ = spoken(Badge("Overdue", style: .status(.critical)), name: "Badge")
        _ = spoken(ToastContent("Changes saved", icon: .sfSymbol("checkmark.circle.fill")), name: "Toast")
        _ = spoken(KeyValue("Customer", value: "Priya Raman"), name: "KeyValue")
        _ = spoken(Text("Jobs", size: .title2, weight: .bold).accessibilityAddTraits(.isHeader), name: "Text heading")
    }

    /// Apple's own controls, read the same way, as the reference.
    func test_dumpVoiceOverApple() {
        _ = spoken(DisclosureGroup("Site Survey", isExpanded: .constant(false)) { SwiftUI.Text("child") }, name: "Apple DisclosureGroup (collapsed)")
        _ = spoken(DisclosureGroup("Site Survey", isExpanded: .constant(true)) { SwiftUI.Text("child") }, name: "Apple DisclosureGroup (expanded)")
        _ = spoken(Form { LabeledContent("Email") { TextField("name@company.com", text: .constant("priya@")) } }.frame(height: 200),
                   name: "Apple TextField in Form")
        _ = spoken(TextField("name@company.com", text: .constant("priya@")), name: "Apple TextField")
        _ = spoken(Toggle("Airplane Mode", isOn: .constant(true)), name: "Apple Toggle")
        _ = spoken(ProgressView(value: 0.45), name: "Apple ProgressView")
    }
}
