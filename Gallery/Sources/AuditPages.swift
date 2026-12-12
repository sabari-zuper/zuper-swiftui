import SwiftUI
import TipKit
import Zuper

/// Native audit (IOS-4997): the same content built with pure Apple SwiftUI ("apple") and with Zuper in
/// `.native` ("zuper"), so screenshots can be measured against each other on iOS 26 / 27.
/// Launch: `-audit <Page> -side apple|zuper`.
struct AuditPage: View {
    let page: String
    let side: String

    var body: some View {
        Group {
            switch (page, side) {
            case ("List", "apple"): AppleList()
            case ("List", _): ZuperList()
            case ("Form", "apple"): AppleForm()
            case ("Form", _): ZuperForm()
            case ("Disclosure", "apple"): AppleDisclosure()
            case ("Disclosure", _): ZuperDisclosure()
            case ("Controls", "apple"): AppleControls()
            case ("Controls", _): ZuperControls()
            case ("Text", "apple"): AppleText()
            case ("Text", _): ZuperText()
            case ("Empty", "apple"): AppleEmpty()
            case ("Empty", _): ZuperEmpty()
            case ("Alert", "apple"): AppleAlert()
            case ("Alert", _): ZuperAlert()
            case ("Select", _): SelectProbe()
            case ("Values", _): ZuperValues()
            case ("DG", _): DisclosureProbe()
            case ("Buttons", "zuperapp"): ZuperButtons().tint(.productNormal)
            case ("FormCases", _): FormCases()
            case ("Picks", "apple"): ApplePicks()
            case ("Progress", _): ProgressStates(apple: side == "apple")
            case ("Inline", "apple"): AppleInline()
            case ("Toasts", _): ToastDemo(native: side != "apple")
            case ("ToastLive", _): ToastLiveDemo(native: side != "apple")
            case ("EmptyImage", "apple"): AppleEmptyImage()
            case ("Redact", "apple"): AppleRedacted()
            case ("Palette", _): PaletteDemo(mode: side)
            case ("Neutrals", _): NeutralsDemo(after: side != "before", inkLightSecondary: side == "after2")
            case ("Redact", _): ZuperSkeletons()
            case ("EmptyImage", _): ZuperEmptyImage()
            case ("ToastPlain", _):
                Color(uiColor: .systemGray6).ignoresSafeArea()
                    .overlay { ToastContent("Added to Bookmarks").zuperVariant(.native) }
            case ("Inline", _): ZuperInline()
            case ("Picks", _): ZuperPicks()
            case ("Checks", "apple"): AppleSelection()
            case ("Checks", _): CheckStates()
            case ("Switches", "apple"): SwitchStates(native: false)
            case ("Switches", _): SwitchStates(native: true)
            case ("Links", "apple"): AppleLinks()
            case ("Links", _): ZuperLinks()
            case ("Buttons", "apple"): AppleButtons()
            case ("Buttons", _): ZuperButtons()
            case ("BL", "apple"): AppleLabels()
            case ("BL", _): ZuperBadgeLists()
            case ("Rows", "apple"): AppleRows()
            case ("Rows", _): ZuperRows()
            case ("CF", "apple"): CustomFieldsToday()
            case ("CF", _): CustomFieldsNative()
            case ("Sections", "apple"): AppleSections()
            case ("Sections", _): ZuperSections()
            case ("Icons", "apple"): AppleIcons()
            case ("Icons", _): ZuperIcons()
            default: SwiftUI.Text("Unknown audit page")
            }
        }
        .accessibilityIdentifier("audit-\(page)-\(side)")
    }
}

// MARK: - Shared content

private let rows = ["General", "Accessibility", "Notifications"]
private let symbols = ["gear", "accessibility", "bell.badge"]
private let tiles: [Color] = [.gray, .blue, .red]

/// Zuper screens are a ScrollView of grouped cards on the grouped background.
private struct ZuperScreen<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NativeMetrics.sectionSpacing) { content }
                .padding(.horizontal, NativeMetrics.sectionMargin)
                .padding(.top, NativeMetrics.sectionSpacing)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .zuperVariant(.native)
    }
}

// MARK: - List rows: ListChoice / KeyValue / Separator / Card vs List(.insetGrouped)

private struct AppleList: View {
    @State private var on = true
    @State private var repeatValue = "Never"
    var body: some View {
        List {
            Section {
                ForEach(0..<3) { i in
                    NavigationLink { EmptyView() } label: { SwiftUI.Text(rows[i]) }
                }
            }
            Section {
                ForEach(0..<3) { i in
                    NavigationLink { EmptyView() } label: {
                        SwiftUI.Label {
                            SwiftUI.Text(rows[i])
                        } icon: {
                            Image(systemName: symbols[i]).foregroundStyle(.white)
                                .frame(width: 30, height: 30)
                                .background(tiles[i], in: RoundedRectangle(cornerRadius: 7.5, style: .continuous))
                        }
                    }
                }
            }
            Section {
                LabeledContent("Version", value: "26.5")
                LabeledContent("Model", value: "iPhone 17 Pro")
                Toggle("Airplane Mode", isOn: $on)
                Picker("Repeat", selection: $repeatValue) {
                    ForEach(["Never", "Daily", "Weekly"], id: \.self) { SwiftUI.Text($0) }
                }
                .pickerStyle(.menu)
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct ZuperList: View {
    var body: some View {
        ZuperScreen {
            Card(contentLayout: .fill, style: .grouped) {
                ForEach(0..<3) { i in
                    ListChoice(rows[i], showSeparator: i < 2)
                }
            }
            Card(contentLayout: .fill, style: .grouped) {
                ForEach(0..<3) { i in
                    ListChoice(rows[i], icon: .sfSymbol(symbols[i]), iconBackgroundColor: tiles[i], showSeparator: i < 2)
                }
            }
            Card(contentLayout: .fill, style: .grouped) {
                KeyValue("Version", value: "26.5", layout: .horizontal).zuperRowPadding()
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                KeyValue("Model", value: "iPhone 17 Pro", layout: .horizontal).zuperRowPadding()
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                HStack {
                    Zuper.Text("Airplane Mode", size: .body)
                    Spacer()
                    Switch(isOn: .constant(true))
                }
                .zuperRowPadding()
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                DropDown("Repeat", value: "Never", placeholder: "Select")
            }
        }
    }
}

// MARK: - Form: InputField / DropDown vs Form rows

private struct AppleForm: View {
    @State private var name = "Priya Raman"
    @State private var email = "priya@"
    @State private var phone = ""
    @State private var title = ""
    @State private var priority = "High"
    var body: some View {
        Form {
            Section {
                LabeledContent("Name") { TextField("Required", text: $name) }
                LabeledContent("Email") { TextField("name@company.com", text: $email) }
                LabeledContent("Phone") { TextField("Optional", text: $phone) }
            } footer: {
                SwiftUI.Text("Enter a valid email address.").foregroundStyle(.red)
            }
            Section { TextField("Job title", text: $title) }
            Section {
                Picker("Priority", selection: $priority) {
                    ForEach(["Low", "High"], id: \.self) { SwiftUI.Text($0) }
                }
                .pickerStyle(.menu)
            }
        }
    }
}

private struct ZuperForm: View {
    var body: some View {
        ZuperScreen {
            Card(contentLayout: .fill, style: .grouped) {
                InputField("Name", value: .constant("Priya Raman"), placeholder: "Required")
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                InputField("Email", value: .constant("priya@"), placeholder: "name@company.com")
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                InputField("Phone", value: .constant(""), placeholder: "Optional",
                           message: .error("Enter a valid email address."))
            }
            Card(contentLayout: .fill, style: .grouped) {
                InputField(value: .constant(""), placeholder: "Job title")
            }
            Card(contentLayout: .fill, style: .grouped) {
                DropDown("Priority", value: "High", placeholder: "Select")
            }
        }
    }
}

// MARK: - Disclosure: Collapse vs DisclosureGroup

private struct AppleDisclosure: View {
    @State private var open = true
    @State private var closed = false
    var body: some View {
        List {
            Section {
                DisclosureGroup("Site Survey", isExpanded: $open) {
                    LabeledContent("Roof type", value: "Asphalt")
                    LabeledContent("Pitch", value: "32°")
                }
            }
            Section {
                DisclosureGroup("Billing", isExpanded: $closed) { SwiftUI.Text("x") }
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct ZuperDisclosure: View {
    @State private var open = true
    @State private var closed = false
    var body: some View {
        ZuperScreen {
            Card(contentLayout: .fill, style: .grouped) {
                Collapse("Site Survey", isExpanded: $open, showSeparator: false) {
                    KeyValue("Roof type", value: "Asphalt", layout: .horizontal)
                        .padding(.vertical, NativeMetrics.rowVerticalPadding)
                        .frame(minHeight: NativeMetrics.rowMinHeight)
                    Separator()
                    KeyValue("Pitch", value: "32°", layout: .horizontal)
                        .padding(.vertical, NativeMetrics.rowVerticalPadding)
                        .frame(minHeight: NativeMetrics.rowMinHeight)
                }
                .padding(.horizontal, NativeMetrics.rowInset)
            }
            Card(contentLayout: .fill, style: .grouped) {
                Collapse("Billing", isExpanded: $closed, showSeparator: false) { EmptyView() }
                    .padding(.horizontal, NativeMetrics.rowInset)
            }
        }
    }
}

// MARK: - Controls: Button / ButtonLink / Switch / segmented Picker / Progress / Checkbox

private struct AppleControls: View {
    @State private var tab = 1
    @State private var on = true
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SwiftUI.Button("Primary") {}.buttonStyle(.borderedProminent).controlSize(.large).frame(maxWidth: .infinity)
                SwiftUI.Button { } label: { SwiftUI.Text("Primary").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
                SwiftUI.Button { } label: { SwiftUI.Text("Secondary").frame(maxWidth: .infinity) }
                    .buttonStyle(.bordered).controlSize(.large).buttonBorderShape(.capsule)
                SwiftUI.Button { } label: { SwiftUI.Text("Small").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent).controlSize(.small).buttonBorderShape(.capsule)
                SwiftUI.Button("Text button") {}.buttonStyle(.borderless)
                Toggle("", isOn: $on).labelsHidden().tint(.green)
                Picker("", selection: $tab) {
                    SwiftUI.Text("One").tag(0); SwiftUI.Text("Two").tag(1); SwiftUI.Text("Three").tag(2)
                }
                .pickerStyle(.segmented)
                ProgressView(value: 0.6)
                HStack {
                    Image(systemName: "checkmark.circle.fill").font(.title3).foregroundStyle(.tint)
                    SwiftUI.Text("Selected")
                    Spacer()
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

private struct ZuperControls: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Zuper.Button("Primary", style: .primary) {}
                Zuper.Button("Primary", style: .primary) {}
                Zuper.Button("Secondary", style: .secondary) {}
                Zuper.Button("Small", style: .primary, size: .small) {}
                ButtonLink("Text button") {}
                Switch(isOn: .constant(true))
                Picker("", selection: .constant(1)) {
                    SwiftUI.Text("One").tag(0); SwiftUI.Text("Two").tag(1); SwiftUI.Text("Three").tag(2)
                }
                .pickerStyle(.segmented).labelsHidden()
                Zuper.Progress(0.6)
                Checkbox("Selected", isChecked: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .zuperVariant(.native)
    }
}

// MARK: - Text styles

private let styles: [(String, Font, TextSize)] = [
    ("Large Title", .largeTitle, .largeTitle), ("Title", .title, .title), ("Title 2", .title2, .title2),
    ("Title 3", .title3, .title3), ("Headline", .headline, .headline), ("Body", .body, .body),
    ("Callout", .callout, .callout), ("Subheadline", .subheadline, .subheadline), ("Footnote", .footnote, .footnote),
    ("Caption", .caption, .caption), ("Caption 2", .caption2, .caption2)
]

private struct AppleText: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(styles, id: \.0) { name, font, _ in
                HStack { SwiftUI.Text(name).font(font); SwiftUI.Text("secondary").font(font).foregroundStyle(.secondary) }
            }
        }
        .padding(16).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemBackground))
    }
}

private struct ZuperText: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(styles, id: \.0) { name, _, size in
                HStack { Zuper.Text(name, size: size, color: .primary); Zuper.Text("secondary", size: size, color: .secondary) }
            }
        }
        .padding(16).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemBackground))
        .zuperVariant(.native)
    }
}

// MARK: - Empty state

private struct AppleEmpty: View {
    var body: some View {
        // No icon: the Zuper side passes no illustration, so text and button can be compared one to one.
        ContentUnavailableView {
            SwiftUI.Label { SwiftUI.Text("No jobs today") } icon: { EmptyView() }
        } description: {
            SwiftUI.Text("New jobs appear here.")
        } actions: {
            SwiftUI.Button("Create job") {}.buttonStyle(.borderedProminent)
        }
    }
}

private struct ZuperEmpty: View {
    var body: some View {
        EmptyState("No jobs today", description: "New jobs appear here.", action: .button("Create job"))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .zuperVariant(.native)
    }
}

// MARK: - Alert / Dialog

private struct AppleAlert: View {
    var body: some View {
        Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
            .alert("Allow notifications?", isPresented: .constant(true)) {
                SwiftUI.Button("Allow") {}
                SwiftUI.Button("Not Now", role: .cancel) {}
            } message: {
                SwiftUI.Text("Get alerts for new jobs.")
            }
    }
}

private struct ZuperAlert: View {
    var body: some View {
        Dialog(title: "Allow notifications?", description: "Get alerts for new jobs.",
               buttons: .primaryAndSecondary(Zuper.Button.Content("Allow"), "Not Now"))
            .zuperVariant(.native)
    }
}

// MARK: - Text selection (review 3/33)

/// Long-press targets: Apple Text, Zuper Text (.native) and Zuper Text (.zuper) with `.textSelection(.enabled)`,
/// and today's `ZText(isSelectable:)`.
private struct SelectProbe: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 40) {
            SwiftUI.Text("Apple value 111").font(.body).textSelection(.enabled)
            Zuper.Text("Zuper native 222", size: .body).textSelection(.enabled).zuperVariant(.native)
            Zuper.Text("Zuper default 333", size: .body).textSelection(.enabled)
            ZText("ZText value 444", size: .body, isSelectable: true) // deprecated on purpose: the old behaviour
        }
        .padding(24)
        .padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Icons (review 5/33)

private let iconRows: [(String, Font, Icon.Size, TextSize)] = [
    ("Compact · caption", .caption, .compact, .caption), ("Default · subheadline", .subheadline, .default, .subheadline),
    ("Comfortable · callout", .callout, .comfortable, .callout), ("Prominent · title 3", .title3, .prominent, .title3)
]

private struct AppleIcons: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(iconRows, id: \.0) { name, font, _, _ in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "star.fill").font(font)
                    SwiftUI.Text(name).font(font)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "photo").font(.subheadline)
                SwiftUI.Text("Image · subheadline").font(.subheadline)
            }
        }
        .padding(24).padding(.top, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct ZuperIcons: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(iconRows, id: \.0) { name, _, size, textSize in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Icon(sfSymbol: "star.fill", size: size)
                    Zuper.Text(name, size: textSize)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                // A custom image (here a rendered symbol) through Icon(image:): it must grow with the text.
                Icon(image: Image(systemName: "photo"), size: .default)
                Zuper.Text("Image · subheadline", size: .subheadline)
            }
        }
        .padding(24).padding(.top, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .zuperVariant(.native)
    }
}

// MARK: - Sections (review 8/33): header, rows, footer, free content

private let sectionText = "Roof inspected on site. Two shingles need replacing before the next storm season."

private struct AppleSections: View {
    var body: some View {
        List {
            Section {
                LabeledContent("Roof type", value: "Asphalt")
                LabeledContent("Pitch", value: "32°")
            } header: {
                SwiftUI.Text("Site Survey")
            } footer: {
                SwiftUI.Text("Measured by the technician on arrival.")
            }
            Section("Notes") {
                SwiftUI.Text(sectionText)
            }
            Section("Billing") {
                LabeledContent("Terms", value: "Net 30")
            }
            Section {
                LabeledContent("Currency", value: "USD")
            } footer: {
                SwiftUI.Text("Set by the account.")
            }
            Section {
                LabeledContent("Tax", value: "8%")
            }
        }
        .listStyle(.insetGrouped)
    }
}

/// The Zuper equivalent today: a Text above the card as the header, rows in Card(.fill), a footnote
/// below as the footer, and free text in Card(.default).
private struct ZuperSections: View {
    var body: some View {
        ZuperScreen {
            Card(header: "Site Survey", footer: "Measured by the technician on arrival.") {
                KeyValue("Roof type", value: "Asphalt", layout: .horizontal).zuperRowPadding()
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                KeyValue("Pitch", value: "32°", layout: .horizontal).zuperRowPadding()
            }
            Card(header: "Notes", contentLayout: .default()) {
                Zuper.Text(sectionText, size: .body)
            }
            Card(header: "Billing") {
                KeyValue("Terms", value: "Net 30", layout: .horizontal).zuperRowPadding()
            }
            Card(header: "", footer: "Set by the account.") {
                KeyValue("Currency", value: "USD", layout: .horizontal).zuperRowPadding()
            }
            Card(contentLayout: .fill, style: .grouped) {
                KeyValue("Tax", value: "8%", layout: .horizontal).zuperRowPadding()
            }
        }
    }
}

// MARK: - Values (review 9/33): KeyValue vertical, measured against the Contacts app's field rows

private struct ZuperValues: View {
    var body: some View {
        ZuperScreen {
            Card(contentLayout: .fill, style: .grouped) {
                KeyValue("mobile", value: "88855 55512").zuperRowPadding()
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                KeyValue("home", value: "88855 51212").zuperRowPadding()
            }
            Card(contentLayout: .fill, style: .grouped) {
                KeyValue("work", value: "John-Appleseed@mac.com").zuperRowPadding()
            }
        }
    }
}

// MARK: - Custom fields: today's CustomFieldCollapseView (rebuilt from its code) vs native Card + Collapse

private let cfRows = [("Roof type", "Asphalt shingle"), ("Pitch", "32°"), ("Gutter guards", "Yes")]

/// Rebuilt from ZCustomFields/CustomFieldCollapseView.swift + CustomFieldView (app): Card(.custom(0,0), .grouped),
/// header callout medium + pencil + chevron.up (inkNormal), 16 pt padding, rows: subheadline inkNormal label,
/// medium blue value.
private struct CustomFieldsToday: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                group("Site Survey", expanded: true)
                group("Billing", expanded: false)
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    func group(_ name: String, expanded: Bool) -> some View {
        Card(contentLayout: .custom(padding: 0, spacing: 0), style: .grouped) {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Zuper.Text(name, size: .callout, weight: .medium)
                    Spacer()
                    Image(systemName: "pencil").font(.body).foregroundStyle(Color.inkNormal)
                    Image(systemName: "chevron.up").font(.body).foregroundStyle(Color.inkNormal)
                        .rotationEffect(.degrees(expanded ? 0 : 180))
                }
                .padding(.vertical, 16)
                if expanded {
                    Separator().padding(.bottom, 5)
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(cfRows, id: \.0) { label, value in
                            VStack(alignment: .leading, spacing: 4) {
                                Zuper.Text(label, size: .subheadline, color: .inkNormal)
                                Zuper.Text(value, color: .custom(.blueNormal), weight: .medium)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

/// Custom fields V2 with Zuper components in .native: Card + Collapse (DisclosureGroup) + KeyValue rows.
private struct CustomFieldsNative: View {
    var body: some View {
        ZuperScreen {
            group("Site Survey", expanded: true)
            group("Billing", expanded: false)
        }
    }

    func group(_ name: String, expanded: Bool) -> some View {
        Card(contentLayout: .fill, style: .grouped) {
            Collapse(name, isExpanded: .constant(expanded), showSeparator: false) {
                ForEach(Array(cfRows.enumerated()), id: \.offset) { index, row in
                    KeyValue(row.0, value: row.1)
                        .padding(.vertical, NativeMetrics.rowVerticalPadding)
                    if index < cfRows.count - 1 { Separator() }
                }
            }
            .padding(.horizontal, NativeMetrics.rowInset)
        }
    }
}

/// iOS 17 chevron colour probe (review 10/33).
private struct DisclosureProbe: View {
    @State private var a = true
    @State private var b = true
    @State private var c = true
    var body: some View {
        VStack(alignment: .leading, spacing: 40) {
            DisclosureGroup("1 bare DisclosureGroup", isExpanded: $a) { SwiftUI.Text("child") }
            Card(contentLayout: .fill, style: .grouped) {
                DisclosureGroup("2 DisclosureGroup in Card", isExpanded: $b) { SwiftUI.Text("child") }
                    .padding(.horizontal, 16)
            }
            .zuperVariant(.native)
            Collapse("3 Collapse, no card", isExpanded: $c) { SwiftUI.Text("child") }
                .zuperVariant(.native)
        }
        .padding(24).padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

// MARK: - Rows (review 11/33): every kind of ListChoice row vs Apple's List row

private struct AppleRows: View {
    @State private var on = true
    @State private var priority = 0
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("General") { EmptyView() }
                    NavigationLink { EmptyView() } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            SwiftUI.Text("Language")
                            SwiftUI.Text("English (US)").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    SwiftUI.Button("Sign Out") {}
                }
                Section {
                    Picker("Priority", selection: $priority) {
                        SwiftUI.Text("High").tag(0)
                        SwiftUI.Text("Low").tag(1)
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                Section {
                    ForEach(["Every Monday", "Every Tuesday", "Every Wednesday"], id: \.self) { day in
                        SwiftUI.Button { } label: {
                            HStack {
                                SwiftUI.Text(day).foregroundStyle(Color(uiColor: .label))
                                Spacer()
                                if day != "Every Tuesday" {
                                    Image(systemName: "checkmark").fontWeight(.semibold)
                                }
                            }
                        }
                    }
                }
                Section {
                    Toggle("Notifications", isOn: $on)
                    HStack {
                        SwiftUI.Text("Products")
                        Spacer()
                        SwiftUI.Button { } label: { Image(systemName: "plus") }.buttonStyle(.bordered).controlSize(.small)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct ZuperRows: View {
    var body: some View {
        ZuperScreen {
            Card(contentLayout: .fill, style: .grouped) {
                ListChoice("General", disclosure: .disclosure())
                ListChoice("Language", description: "English (US)", disclosure: .disclosure())
                ListChoice("Sign Out", titleColor: .custom(.systemBlue), disclosure: .none, showSeparator: false)
            }
            Card(contentLayout: .fill, style: .grouped) {
                ListChoice("High", disclosure: .radio(isChecked: true))
                ListChoice("Low", disclosure: .radio(isChecked: false), showSeparator: false)
            }
            Card(contentLayout: .fill, style: .grouped) {
                ListChoice("Every Monday", disclosure: .checkbox(isChecked: true))
                ListChoice("Every Tuesday", disclosure: .checkbox(isChecked: false))
                ListChoice("Every Wednesday", disclosure: .checkbox(isChecked: true), showSeparator: false)
            }
            Card(contentLayout: .fill, style: .grouped) {
                ListChoice("Notifications", disclosure: .switch(isOn: true))
                ListChoice("Products", disclosure: .button(type: .add), showSeparator: false)
            }
        }
    }
}

// MARK: - BadgeList (review 18/33): Job status history details vs Apple's Label

private struct AppleLabels: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    SwiftUI.Label("Today, 2:30 PM", systemImage: "clock")
                    SwiftUI.Label("Priya Raman", systemImage: "person")
                    SwiftUI.Label("Roof inspected, two shingles to replace", systemImage: "text.alignleft")
                    SwiftUI.Button { } label: { SwiftUI.Label("View checklist", systemImage: "text.document") }
                }
                .font(.subheadline)
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct ZuperBadgeLists: View {
    var body: some View {
        ZuperScreen {
            Card(contentLayout: .default(spacing: 8), style: .grouped) {
                BadgeList("Today, 2:30 PM", icon: .sfSymbol("clock", color: nil), style: .status(.info))
                BadgeList("Priya Raman", icon: .sfSymbol("person", color: nil), style: .status(.info))
                BadgeList("Roof inspected, two shingles to replace", icon: .sfSymbol("text.alignleft", color: nil), style: .status(.info))
                BadgeList("View checklist", icon: .sfSymbol("text.document", color: nil), style: .status(.info), labelColor: .custom(.blueNormal))
            }
        }
    }
}

// MARK: - Buttons (review 20/33): every style / size the app uses vs Apple's bordered buttons

private struct AppleButtons: View {
    var body: some View {
        VStack(spacing: 16) {
            SwiftUI.Button { } label: { SwiftUI.Text("Primary").frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
            SwiftUI.Button { } label: { SwiftUI.Text("Secondary").frame(maxWidth: .infinity) }
                .buttonStyle(.bordered).controlSize(.large).buttonBorderShape(.capsule)
            SwiftUI.Button { } label: { SwiftUI.Text("Neutral").frame(maxWidth: .infinity) }
                .buttonStyle(.bordered).controlSize(.large).buttonBorderShape(.capsule).tint(.primary)
            SwiftUI.Button(role: .destructive) { } label: { SwiftUI.Text("Delete").frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
            SwiftUI.Button { } label: { SwiftUI.Label("Add photo", systemImage: "camera").frame(maxWidth: .infinity) }
                .buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
            HStack(spacing: 16) {
                SwiftUI.Button("Create job") {}.buttonStyle(.borderedProminent).controlSize(.regular).buttonBorderShape(.capsule)
                SwiftUI.Button("Small") {}.buttonStyle(.borderedProminent).controlSize(.small).buttonBorderShape(.capsule)
                SwiftUI.Button { } label: { Image(systemName: "plus") }.buttonStyle(.bordered).controlSize(.small).buttonBorderShape(.capsule)
            }
        }
        .padding(16).padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(uiColor: .systemBackground))
    }
}

private struct ZuperButtons: View {
    var body: some View {
        VStack(spacing: 16) {
            Zuper.Button("Primary", style: .primary) {}
            Zuper.Button("Secondary", style: .secondary) {}
            Zuper.Button("Neutral", style: .neutral) {}
            Zuper.Button("Delete", style: .destructive) {}
            Zuper.Button("Add photo", icon: .sfSymbol("camera"), style: .primary) {}
            HStack(spacing: 16) {
                Zuper.Button("Create job", style: .primary) {}.idealSize()
                Zuper.Button("Small", style: .primary, size: .small) {}.idealSize()
                Zuper.Button(.sfSymbol("plus"), style: .secondary, size: .small) {}.fixedSize()
            }
        }
        .padding(16).padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(uiColor: .systemBackground))
        .zuperVariant(.native)
    }
}

// MARK: - Links (review 21/33): ButtonLink vs Apple's text buttons (.borderless)

private struct AppleLinks: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            SwiftUI.Button("View all") {}.buttonStyle(.borderless)
            SwiftUI.Button { } label: { SwiftUI.Label("Add note", systemImage: "plus") }.buttonStyle(.borderless)
            SwiftUI.Button(role: .destructive) { } label: { SwiftUI.Text("Remove") }.buttonStyle(.borderless)
            SwiftUI.Button("Edit") {}.buttonStyle(.borderless).tint(.primary)
            SwiftUI.Button { } label: { Image(systemName: "square.and.pencil") }.buttonStyle(.borderless)
        }
        .padding(24).padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct ZuperLinks: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            ButtonLink("View all") {}
            ButtonLink("Add note", icon: .sfSymbol("plus")) {}
            ButtonLink("Remove", colorStyle: .destructive) {}
            ButtonLink("Edit", colorStyle: .custom(colors: (normal: .inkDark, active: .inkDark))) {}
            ButtonLink("", icon: .sfSymbol("square.and.pencil")) {}
        }
        .padding(24).padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .tint(.productNormal)      // the Zuper app's root tint
        .zuperVariant(.native)
    }
}

// MARK: - Switches (review 22/33): on / off / disabled, real rendering (off-screen snapshots lose the knob)

private struct SwitchStates: View {
    let native: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            row("On", on: true, enabled: true)
            row("Off", on: false, enabled: true)
            row("On, disabled", on: true, enabled: false)
            row("Off, disabled", on: false, enabled: false)
        }
        .padding(24).padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder func row(_ title: String, on: Bool, enabled: Bool) -> some View {
        HStack {
            SwiftUI.Text(title)
            Spacer()
            if native {
                Zuper.Switch(isOn: .constant(on), isEnabled: enabled, accessibilityLabel: title)
            } else {
                Toggle(title, isOn: .constant(on)).labelsHidden().disabled(!enabled)
            }
        }
    }
}

// MARK: - Checkbox / Radio (review 23-24/33), with the Zuper app's black root tint

private struct CheckStates: View {
    @State private var a = true
    @State private var b = false
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Checkbox("Save card for future payments", isChecked: true) {}
            Checkbox("Add existing parts as options", description: "Copies the parts list", isChecked: false) {}
            Checkbox("Disabled, checked", state: .disabled, isChecked: true) {}
            Radio("All day", isChecked: true) {}
            Radio("Custom time", isChecked: false) {}
            HStack { Zuper.Text("Inline (no title):", size: .body); Checkbox(isChecked: true) {} ; Checkbox(isChecked: false) {} }
        }
        .padding(24).padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .tint(.productNormal)
        .zuperVariant(.native)
    }
}

/// Apple's selection circle: a List in edit mode with multiple selection (as in Mail / Files "Select").
private struct AppleSelection: View {
    @State private var selection: Set<String> = ["Save card for future payments", "All day"]
    private let items = ["Save card for future payments", "Add existing parts as options", "All day", "Custom time"]
    var body: some View {
        List(items, id: \.self, selection: $selection) { SwiftUI.Text($0) }
            .listStyle(.plain)
            .environment(\.editMode, .constant(.active))
    }
}

// MARK: - Neutral colours (Ink, Icon, Cloud, White, Screen) in a real-looking screen: before (3.0.13) / after (iOS)

private struct NeutralsDemo: View {
    let after: Bool
    var inkLightSecondary = false
    private func c(_ zuper: String, _ system: UIColor) -> Color {
        after ? Color(uiColor: system) : Color(uiColor: UIColor(named: zuper, in: .current, compatibleWith: nil)!)
    }
    private var screen: Color { c("Screen", .systemGroupedBackground) }
    private var card: Color { c("White", .secondarySystemGroupedBackground) }
    private var ink: Color { c("Ink Dark", .label) }
    private var inkNormal: Color { c("Ink Normal", .secondaryLabel) }
    private var inkLight: Color { c("Ink Light", inkLightSecondary ? .secondaryLabel : .tertiaryLabel) }
    private var line: Color { c("Cloud Normal", .opaqueSeparator) }
    private var fill: Color { c("Cloud Light", .tertiarySystemFill) }
    private var chip: Color { c("Cloud Dark", .systemGray4) }
    private var iconSecondary: Color { c("Icon Secondary", .secondaryLabel) }

    private func row(_ icon: String, _ label: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(iconSecondary).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                SwiftUI.Text(label).font(.subheadline).foregroundStyle(inkNormal)
                SwiftUI.Text(value).font(.body).foregroundStyle(ink)
            }
            Spacer()
        }
        .padding(.vertical, 10)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    SwiftUI.Text("Roof inspection").font(.largeTitle.bold()).foregroundStyle(ink)
                    SwiftUI.Text("Job #10423 · Created 2 days ago").font(.subheadline).foregroundStyle(inkNormal)
                }
                HStack(spacing: 8) {
                    ForEach(["Residential", "Priority", "Warranty"], id: \.self) {
                        SwiftUI.Text($0).font(.footnote.weight(.medium)).foregroundStyle(ink)
                            .padding(.horizontal, 10).padding(.vertical, 5).background(chip, in: Capsule())
                    }
                }
                VStack(spacing: 0) {
                    row("person", "Customer", "Priya Raman")
                    line.frame(height: 1).padding(.leading, 34)
                    row("mappin.and.ellipse", "Address", "12 Lake View Road, Chennai")
                    line.frame(height: 1).padding(.leading, 34)
                    row("clock", "Scheduled", "Today, 9:00 – 11:00 AM")
                }
                .padding(.horizontal, 16).background(card, in: RoundedRectangle(cornerRadius: 20))
                VStack(alignment: .leading, spacing: 8) {
                    SwiftUI.Text("Notes").font(.headline).foregroundStyle(ink)
                    SwiftUI.Text("Add a note for the technician").font(.body).foregroundStyle(inkLight)
                        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                        .background(fill, in: RoundedRectangle(cornerRadius: 10))
                    SwiftUI.Text("Last edited by Arun K · 10:42 AM").font(.footnote).foregroundStyle(inkLight)
                }
                .padding(16).background(card, in: RoundedRectangle(cornerRadius: 20))
            }
            .padding(16)
        }
        .background(screen)
    }
}

// MARK: - Status colours in a real-looking screen: before (3.0.13) / after (iOS colours) / fixed (decision C3)

private struct PaletteDemo: View {
    let mode: String   // "before", "after", "fixed"
    private func asset(_ name: String) -> Color { Color(uiColor: UIColor(named: name, in: .current, compatibleWith: nil)!) }

    /// Filled colour behind white text.
    private func fill(_ status: Status) -> Color {
        switch mode {
        case "before": return asset(["Blue Normal", "Green Normal", "Orange Normal", "Red Normal"][index(status)])
        case "fixed": return Color(uiColor: status.nativeSolidFillColor)
        default: return status.nativeColor
        }
    }
    /// Tinted badge: text and background.
    private func tintText(_ status: Status) -> Color {
        mode == "before" ? asset(["Blue Dark", "Green Dark", "Orange Dark", "Red Dark"][index(status)]) : Color(uiColor: status.nativeTintedTextColor)
    }
    private func tintBack(_ status: Status) -> Color {
        mode == "before" ? asset(["Blue Light", "Green Light", "Orange Light", "Red Light"][index(status)]) : status.nativeColor.opacity(0.15)
    }
    /// Selection and focus (Checkbox, focus ring, help text).
    private var selection: Color {
        switch mode {
        case "before": return asset("Indico Normal")
        case "fixed": return Color(uiColor: .systemBlue)
        default: return Color(uiColor: .systemIndigo)
        }
    }
    private func index(_ s: Status) -> Int { [Status.info, .success, .warning, .critical].firstIndex(of: s)! }

    private func filledBadge(_ text: String, _ s: Status) -> some View {
        SwiftUI.Text(text).font(.footnote.weight(.semibold)).foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.vertical, 4).background(fill(s), in: Capsule())
    }
    private func tintBadge(_ text: String, _ s: Status) -> some View {
        SwiftUI.Text(text).font(.footnote.weight(.semibold)).foregroundStyle(tintText(s))
            .padding(.horizontal, 10).padding(.vertical, 4).background(tintBack(s), in: Capsule())
    }
    private func job(_ title: String, _ time: String, badge: some View) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                SwiftUI.Text(title).font(.body)
                SwiftUI.Text(time).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            badge
        }
        .padding(.vertical, 10)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    SwiftUI.Text("Jobs").font(.largeTitle.bold())
                    Spacer()
                    Image(systemName: "bell").font(.title2)
                        .overlay(alignment: .topTrailing) {
                            SwiftUI.Text("3").font(.caption2.weight(.bold)).foregroundStyle(.white)
                                .frame(width: 18, height: 18).background(fill(.critical), in: Circle()).offset(x: 8, y: -6)
                        }
                }
                VStack(spacing: 0) {
                    job("Roof inspection", "9:00 AM · Priya Raman", badge: filledBadge("Completed", .success))
                    Divider()
                    job("Gutter repair", "11:30 AM · Arun K", badge: tintBadge("In progress", .info))
                    Divider()
                    job("Panel install", "2:00 PM · Meena S", badge: filledBadge("Overdue", .critical))
                    Divider()
                    job("Site survey", "4:00 PM · John D", badge: tintBadge("On hold", .warning))
                }
                .padding(.horizontal, 16).background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                HStack(spacing: 10) {
                    SwiftUI.Text("Start job").font(.body.weight(.semibold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 13).background(fill(.success), in: Capsule())
                    SwiftUI.Text("Cancel job").font(.body.weight(.semibold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 13).background(fill(.critical), in: Capsule())
                }
                VStack(alignment: .leading, spacing: 12) {
                    SwiftUI.Text("Checklist").font(.headline)
                    ForEach(["Photos of the roof", "Customer signature"], id: \.self) { item in
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.square.fill").font(.title3).foregroundStyle(selection)
                            SwiftUI.Text(item)
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        SwiftUI.Text("Notes").font(.subheadline.weight(.medium))
                        SwiftUI.Text("Two shingles need replacing").padding(12).frame(maxWidth: .infinity, alignment: .leading)
                            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(selection, lineWidth: 2))
                        Label("Visible to the customer", systemImage: "info.circle").font(.footnote).foregroundStyle(selection)
                    }
                }
                .padding(16).background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }
}


// MARK: - Skeleton vs SwiftUI's placeholder redaction (review 33/33)

private struct AppleRedacted: View {
    var body: some View {
        List {
            ForEach(0..<4) { _ in
                HStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill").font(.largeTitle)
                    VStack(alignment: .leading, spacing: 4) {
                        SwiftUI.Text("Priya Raman roof job")
                        SwiftUI.Text("Today 9:00 AM").font(.subheadline)
                    }
                }
            }
        }
        .redacted(reason: .placeholder)
    }
}

private struct ZuperSkeletons: View {
    var body: some View {
        List {
            ForEach(0..<4) { _ in
                HStack(spacing: 12) {
                    Skeleton(.atomic(.circle)).frame(width: 34, height: 34)
                    VStack(alignment: .leading, spacing: 4) {
                        Skeleton(.atomic(.rectangle)).frame(width: 170, height: 17)
                        Skeleton(.atomic(.rectangle)).frame(width: 100, height: 15)
                    }
                }
            }
        }
        .zuperVariant(.native)
    }
}

// MARK: - EmptyState with the app's own illustration (review 32/33)

private struct AppleEmptyImage: View {
    var body: some View {
        VStack(spacing: 0) {
            ContentUnavailableView {
                SwiftUI.Label("No jobs today", systemImage: "calendar")
            } description: { SwiftUI.Text("New jobs appear here.") }
            Divider()
            ContentUnavailableView {
                SwiftUI.Label { SwiftUI.Text("No jobs today") } icon: { Image("ic_emptyPlaceholder") }
            } description: { SwiftUI.Text("New jobs appear here.") }
        }
    }
}

private struct ZuperEmptyImage: View {
    var body: some View {
        VStack(spacing: 0) {
            EmptyState("No jobs today", description: "New jobs appear here.", imgName: "ic_emptyPlaceholder", bundle: .main)
                .frame(maxHeight: .infinity)
            Divider()
            EmptyState("No jobs today", description: "New jobs appear here.", imgName: "ic_emptyPlaceholder", bundle: .main,
                       layout: .frame(maxHeight: 56))
                .frame(maxHeight: .infinity)
        }
        .zuperVariant(.native)
    }
}

// MARK: - Toast in place (DS-5, IOS-5119): the real queue overlay on a tab screen; native sits at the bottom
private struct ToastLiveDemo: View {
    let native: Bool
    @StateObject private var queue = ToastQueue()
    var body: some View {
        TabView {
            List {
                Section("Today") {
                    ForEach(["Roof inspection", "Gutter repair", "Panel install", "Site survey", "Follow-up visit", "Final walkthrough", "Estimate review"], id: \.self) {
                        LabeledContent($0, value: "9:00 AM")
                    }
                }
            }
            .overlay(alignment: .top) { Toast(toastQueue: queue) }
            .tabItem { Label("Jobs", systemImage: "briefcase") }
            Color.clear.tabItem { Label("Quotes", systemImage: "doc.text") }
            Color.clear.tabItem { Label("More", systemImage: "ellipsis") }
        }
        .zuperVariant(native ? .native : .zuper)
        .onAppear { queue.add("Note added", icon: .sfSymbol("checkmark.circle.fill", color: .greenNormal)) }
    }
}

// MARK: - Toast (review 31/33): no Apple control; native HUD (side "zuper") vs the .zuper toast (side "apple")

private struct ToastDemo: View {
    let native: Bool
    var body: some View {
        List {
            Section("Today") {
                ForEach(["Roof inspection", "Gutter repair", "Panel install", "Site survey", "Follow-up visit"], id: \.self) {
                    LabeledContent($0, value: "9:00 AM")
                }
            }
        }
        .overlay(alignment: .top) {
            VStack(spacing: 14) {
                ToastContent("Changes saved")
                ToastContent("Note added", icon: .sfSymbol("checkmark.circle.fill"))
                ToastContent("Couldn't reach the server. Check your connection and try again.")
            }
            .padding(.top, 8)
        }
        .zuperVariant(native ? .native : .zuper)
    }
}

// MARK: - Inline message (review 29/33): Apple's nearest control is TipKit's TipView; errors are red section footers

private struct InlineTip: Tip {
    let id: String
    let titleText: String
    let messageText: String
    let symbol: String
    let tint: Color
    let actionTitles: [String]
    var title: SwiftUI.Text { SwiftUI.Text(titleText) }
    var message: SwiftUI.Text? { SwiftUI.Text(messageText) }
    var image: Image? { Image(systemName: symbol) }
    var actions: [Action] { actionTitles.map { Action(title: $0) } }
}

private struct AppleInline: View {
    init() {
        try? Tips.resetDatastore()
        try? Tips.configure([.displayFrequency(.immediate)])
    }
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                TipView(InlineTip(id: "i", titleText: "Multi-trade proposal", messageText: "The first group is the primary trade.",
                                  symbol: "info.circle.fill", tint: .blue, actionTitles: []))
                TipView(InlineTip(id: "w", titleText: "Punch in first", messageText: "Punch in before you start this job.",
                                  symbol: "exclamationmark.triangle.fill", tint: .orange, actionTitles: []))
                    .tint(.orange)
                TipView(InlineTip(id: "c", titleText: "Payment pending", messageText: "A previous payment is still processing.",
                                  symbol: "xmark.octagon.fill", tint: .red, actionTitles: ["Retry", "Cancel"]))
                    .tint(.red)
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

private struct ZuperInline: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Zuper.Alert("Multi-trade proposal", description: "The first group is the primary trade.", icon: .infoCircle, status: .info)
                Zuper.Alert("Punch in first", description: "Punch in before you start this job.", icon: .sfSymbol("exclamationmark.triangle.fill"), status: .warning)
                Zuper.Alert("Payment pending", description: "A previous payment is still processing.", icon: .sfSymbol("xmark.octagon.fill"),
                            buttons: .primaryAndSecondary("Retry", "Cancel"), status: .critical)
                Zuper.Alert("Missing data", description: "Add a customer to continue.", icon: .sfSymbol("xmark.octagon.fill"), status: .critical,
                            applyStatusColor: true)
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .zuperVariant(.native)
    }
}

// MARK: - Progress (review 28/33): values and the app's ZuperPay pattern (label above the bar)

private struct ProgressStates: View {
    let apple: Bool
    private let values: [Double] = [0, 0.3, 0.6, 1]
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            ForEach(values, id: \.self) { value in
                if apple { ProgressView(value: value) } else { Zuper.Progress(value) }
            }
            VStack(spacing: 8) {
                SwiftUI.Text("Downloading update 45%").font(.callout)
                if apple { ProgressView(value: 0.45) } else { Zuper.Progress(0.45) }
            }
        }
        .padding(20)
        .frame(maxHeight: .infinity, alignment: .top)
        .zuperVariant(.native)
    }
}

// MARK: - DropDown cases the app uses (review 27/33): menu, navigation, no mark, placeholder, required

private struct ApplePicks: View {
    @State private var priority = "High"
    @State private var team = ""
    var body: some View {
        Form {
            Section {
                Picker("Priority", selection: $priority) {
                    ForEach(["Low", "High"], id: \.self) { SwiftUI.Text($0) }
                }
                .pickerStyle(.menu)
                NavigationLink { EmptyView() } label: { LabeledContent("Language", value: "English") }
                Picker("Team", selection: $team) {
                    SwiftUI.Text("Select").tag("")
                    SwiftUI.Text("North").tag("North")
                }
                .pickerStyle(.menu)
            }
        }
    }
}

private struct ZuperPicks: View {
    var body: some View {
        ZuperScreen {
            Card(contentLayout: .fill, style: .grouped) {
                DropDown("Priority", value: "High")
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                DropDown("Language", value: "English", suffix: .chevronRight)
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                DropDown("Team", value: nil, placeholder: "Select")
            }
            Card(contentLayout: .fill, style: .grouped) {
                DropDown("Customer <ref>*</ref>", labelAccentColor: .redNormal, value: "Acme Roofing", suffix: .none)
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                DropDown("Start date", prefix: .datePicker, value: "Dec 4, 2026", suffix: .datePicker,
                         message: .error("Start date is required."))
            }
        }
    }
}

// MARK: - InputField edge cases the app uses (review 26/33)

private struct FormCases: View {
    @State private var amount = "120.00"
    @State private var password = "secret1"
    @State private var empty = ""
    var body: some View {
        ZuperScreen {
            Card(header: "Payment") {
                InputField("Amount <ref>*</ref>", labelAccentColor: .redNormal, value: $amount, prefixContent: "$",
                           placeholder: "0.00", keyboard: .decimalPad)
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                InputField("Phone", value: $empty, prefixContent: "+1", placeholder: "Mobile number", keyboard: .phonePad)
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                InputField("Width", value: .constant("12"), sufixContent: "ft", placeholder: "0")
            }
            Card(header: "Account") {
                InputField("Password", value: $password, placeholder: "Required", isSecure: true)
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                InputField("Disabled", value: .constant("Read only"), state: .disabled)
            }
        }
    }
}
