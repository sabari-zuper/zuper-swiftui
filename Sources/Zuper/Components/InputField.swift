import SwiftUI
import UIKit

/// Style variant for Zuper InputField component.
public enum InputFieldStyle {

    /// Style with label positioned above the InputField.
    case `default`
    /// Style with compact label positioned inside the InputField.
    case compact
}

/// Also known as textbox. Offers users a simple input for a form.
///
/// When you have additional information or helpful examples, include placeholder text to help users along.
/// - Important: Component expands horizontally unless prevented by `fixedSize` modifier.
public struct InputField<Value>: View where Value: LosslessStringConvertible {

    @Environment(\.zuperVariant) private var variant

    private enum Mode {
        case actionsHandler(onEditingChanged: (Bool) -> Void, onCommit: () -> Void, isSecure: Bool)
        case formatter(formatter: Formatter)
    }

    @Binding private var value: Value
    @Binding private var messageHeight: CGFloat
    @State private var isEditing: Bool = false
    @State private var isSecureTextRedacted: Bool = true
    @FocusState private var inputFocus: Bool

    let label: String
    let labelAccentColor: UIColor?
    let placeholder: String
    let prefix: Icon.Content
    let suffix: Icon.Content
    let prefixContent: String?
    let sufixContent: String?
    let state: InputState
    let textContent: UITextContentType?
    let keyboard: UIKeyboardType
    let autocapitalization: UITextAutocapitalizationType
    let isAutocompleteEnabled: Bool
    let passwordStrength: PasswordStrengthIndicator.PasswordStrength
    let message: Message?
    let style: InputFieldStyle
    let suffixAction: (() -> Void)?
    let isFocus: Bool
    let suffixColor: Color?

    private let mode: Mode

    public var body: some View {
        if variant == .native {
            nativeBody
        } else {
            zuperBody
        }
    }

    /// Native: a form row (``NativeFormRow``): label left, field right; the same text field, prefix /
    /// suffix, secure toggle and message as the Zuper body.
    private var nativeBody: some View {
        NativeFormRow(label: label, labelAccentColor: labelAccentColor, message: message, isDisabled: state == .disabled) {
            HStack(alignment: .firstTextBaseline, spacing: .xSmall) {
                if prefix.isEmpty == false {
                    Icon(content: prefix, size: .default)
                        .foregroundColor(Color(uiColor: .secondaryLabel))
                } else if let prefixContent, prefixContent.isEmpty == false {
                    // Text before the value ("$", "+1"), as in the Zuper body.
                    Text(prefixContent, size: .body, color: .secondary)
                }
                input
                    .textFieldStyle(.plain)
                    .autocapitalization(effectiveAutocapitalization)
                    .disableAutocorrection(isAutocompleteEnabled == false)
                    .textContentType(textContent)
                    .keyboardType(keyboard)
                    .font(.body)
                    .background(nativePlaceholder, alignment: .leading)
                    .disabled(state == .disabled)
                    .focused($inputFocus)
                    // Cursor and selection handles in system blue, whatever the app tint (C2: selection is blue).
                    .tint(Color(uiColor: .systemBlue))
                    .accessibility(.inputValue)
                sufixContentLabel
                if suffix.isEmpty == false {
                    Icon(content: suffix, size: .default)
                        .foregroundColor(suffixColor ?? Color(uiColor: .tertiaryLabel))
                        .onTapGesture { suffixAction?() }
                        .accessibility(addTraits: suffixAction == nil ? [] : .isButton)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isEditing = true
            inputFocus = true
        }
        .onChange(of: inputFocus) { isFocused in
            isEditing = isFocused
        }
        .accessibilityElement(children: .contain)
        .accessibility(label: .init(label))
        .accessibility(value: .init(value.description))
        .accessibility(hint: .init(messageDescription.isEmpty ? placeholder : messageDescription))
        .onAppear {
            // isFocus: open the keyboard when the field appears, as the Zuper body does.
            if isFocus {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { isEditing = true }
                inputFocus = true
            }
        }
    }

    private var zuperBody: some View {
        FieldWrapper(
            fieldLabel,
            labelAccentColor: labelAccentColor,
            message: message,
            messageHeight: $messageHeight
        ) {
            InputContent(
                prefix: prefix,
                suffix: suffix,
                state: state,
                message: message,
                isEditing: isEditing,
                suffixAction: suffixAction,
                suffixColor: suffixColor
            ) {
                HStack(alignment: .firstTextBaseline, spacing: .small) {
                    compactLabel

                    input
                        .textFieldStyle(TextFieldStyle(leadingPadding: 0))
                        .autocapitalization(effectiveAutocapitalization)
                        .disableAutocorrection(isAutocompleteEnabled == false)
                        .textContentType(textContent)
                        .keyboardType(keyboard)
                        .zuperFont(size: TextSize.body.value, style: .body)
                        .accentColor(.indicoNormal)
                        .background(textFieldPlaceholder, alignment: .leading)
                        .disabled(state == .disabled)
                        .focused($inputFocus)
                        .accessibility(.inputValue)
                    
                    sufixContentLabel
                }
            }
        } footer: {
            PasswordStrengthIndicator(passwordStrength: passwordStrength)
                .padding(.top, .xxSmall)
        }
        .onTapGesture {
            isEditing = true
            inputFocus = true
        }
        .onChange(of: inputFocus) { isFocused in
            isEditing = isFocused
        }
        .accessibilityElement(children: .contain)
        .accessibility(label: .init(label))
        .accessibility(value: .init(value.description))
        .accessibility(hint: .init(messageDescription.isEmpty ? placeholder : messageDescription))
        .accessibility(addTraits: .isButton)
        .onAppear {
            if isFocus {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    isEditing = true
                }
                inputFocus = true
            }
        }
//        .onDisappear {
//            // iOS 26 SwiftUI race: TextField's textFieldDidEndEditing can write
//            // back to StateOrBinding storage during view teardown, such as lazy cell
//            // recycling, navigation pop, or sheet dismissal. Clearing focus here
//            // forces the commit while storage is still valid.
//            inputFocus =  false
//        }
    }

    @ViewBuilder var input: some View {
        switch mode {
            case .actionsHandler(let onEditingChanged, let onCommit, let isSecure):
                if isSecure {
                    HStack(spacing: 0) {
                        secureField(onEditingChanged: onEditingChanged, onCommit: onCommit)
                        secureTextRedactedToggle
                    }
                } else {
                    textField(onEditingChanged: onEditingChanged, onCommit: onCommit)
                }
            case .formatter(let formatter):
                TextField("", value: $value, formatter: formatter)
        }
    }

    /// As a `TextField` prompt: `.body` in the system placeholder colour.
    @ViewBuilder private var nativePlaceholder: some View {
        if showPlaceholder {
            Text(placeholder, size: .body, color: .custom(.placeholderText))
        }
    }

    @ViewBuilder var textFieldPlaceholder: some View {
        if showPlaceholder {
            Text(placeholder, color: .none)
                .foregroundColor(state.placeholderColor)
        }
    }

    @ViewBuilder var compactLabel: some View {
        if style == .compact {
            Text(label, color: .custom(compactLabelColor), weight: .medium)
        }
        else if let prefixContent = self.prefixContent, !prefixContent.isEmpty && self.prefix == .none {
            Text(prefixContent, color: .inkNormal, weight: .regular)
        }
    }
    
    @ViewBuilder var sufixContentLabel: some View {
         if let sufixContent = self.sufixContent, !sufixContent.isEmpty && self.suffix == .none {
            Text(sufixContent, color: .inkNormal, weight: .regular)
                 .padding(.trailing, 6)
        }
    }

    @ViewBuilder var secureTextRedactedToggle: some View {
        if value.description.isEmpty == false, state != .disabled {
            Icon(content: isSecureTextRedacted ? .visibilityOn : .visibilityOff)
                .padding(.vertical, .xSmall)
                .padding(.horizontal, .small)
                .contentShape(Rectangle())
                .onTapGesture {
                    isSecureTextRedacted.toggle()
                }
                .accessibility(addTraits: .isButton)
                .accessibility(.inputFieldPasswordToggle)
                .opacity(state == .disabled ? 0 : 1)
        }
    }

    @ViewBuilder func secureField(
        onEditingChanged: @escaping (Bool) -> Void,
        onCommit: @escaping () -> Void
    ) -> some View {
        SecureTextField(
            text: Binding(
                get: { self.value.description },
                set: { self.value = Value.init($0) ?? self.value }
            ),
            isSecured: $isSecureTextRedacted,
            isEditing: $isEditing,
            style: .init(
                textContentType: textContent,
                keyboardType: keyboard,
                // Native: the system body font and placeholder, like the other native fields (review 26/33).
                font: variant == .native ? .preferredFont(forTextStyle: .body)
                                         : .zuper(size: TextSize.body.value, weight: .regular, textStyle: .body),
                state: state
            ),
            onEditingChanged: onEditingChanged,
            onCommit: onCommit
        )
        .background(variant == .native ? AnyView(nativePlaceholder) : AnyView(textFieldPlaceholder), alignment: .leading)
    }

    @ViewBuilder func textField(
        onEditingChanged: @escaping (Bool) -> Void,
        onCommit: @escaping () -> Void
    ) -> some View {
        TextField(
            "",
            text: Binding(
                get: { self.value.description },
                set: { self.value = Value.init($0) ?? self.value }
            ),
            onEditingChanged: { isEditing in
                self.isEditing = isEditing
                onEditingChanged(isEditing)
            },
            onCommit: onCommit
        )
        .padding(.trailing, suffix == .none ? .small : 0)
    }

    var isSecure: Bool {
        switch mode {
            case .actionsHandler(_, _, let isSecure):
                return isSecure
            case .formatter(_):
                return false
        }
    }

    var fieldLabel: String {
        switch style {
            case .default:          return label
            case .compact:          return ""
        }
    }

    var messageDescription: String {
        message?.description ?? ""
    }

    var compactLabelColor: UIColor {
        showPlaceholder ? .inkDark : .inkLight
    }

    var showPlaceholder: Bool {
        value.description.isEmpty
    }

    /// Email and URL entry is case-sensitive/lowercase by convention, so force
    /// autocapitalization off for those keyboards regardless of the caller's value.
    var effectiveAutocapitalization: UITextAutocapitalizationType {
        switch keyboard {
            case .emailAddress, .URL:   return .none
            default:                    return autocapitalization
        }
    }
}

public extension InputField {

    /// Creates Zuper InputField component.
    ///
    /// - Parameters:
    ///     - message: Message below InputField.
    ///     - messageHeight: Binding to the current height of message.
    ///     - suffixAction: Optional separate action on suffix icon tap.
    init(
        _ label: String = "",
        labelAccentColor: UIColor? = nil,
        value: Binding<Value>,
        prefix: Icon.Content = .none,
        suffix: Icon.Content = .none,
        prefixContent: String? = nil,
        sufixContent: String? = nil,
        placeholder: String = "",
        state: InputState = .default,
        textContent: UITextContentType? = nil,
        keyboard: UIKeyboardType = .default,
        autocapitalization: UITextAutocapitalizationType = .sentences,
        isAutocompleteEnabled: Bool = false,
        isSecure: Bool = false,
        passwordStrength: PasswordStrengthIndicator.PasswordStrength = .empty,
        message: Message? = nil,
        messageHeight: Binding<CGFloat> = .constant(0),
        style: InputFieldStyle = .default,
        isFocus: Bool = false,
        suffixColor: Color? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping () -> Void = {},
        suffixAction: (() -> Void)? = nil
    ) where Value == String {
        self.init(
            label,
            labelAccentColor: labelAccentColor,
            value: value,
            prefix: prefix,
            suffix: suffix,
            prefixContent: prefixContent,
            sufixContent: sufixContent,
            placeholder: placeholder,
            state: state,
            textContent: textContent,
            keyboard: keyboard,
            autocapitalization: autocapitalization,
            isAutocompleteEnabled: isAutocompleteEnabled,
            passwordStrength: passwordStrength,
            message: message,
            messageHeight: messageHeight,
            style: style,
            mode: .actionsHandler(onEditingChanged: onEditingChanged, onCommit: onCommit, isSecure: isSecure), isFocus: isFocus,
            suffixColor: suffixColor,
            suffixAction: suffixAction
        )
    }

    /// Creates Zuper InputField component using a provided Formatter
    /// that will format an input without changing underlying value when it's committed
    ///
    /// - Parameters:
    ///     - message: Message below InputField.
    ///     - messageHeight: Binding to the current height of message.
    ///     - formatter: A formatter to use when converting between the
    ///     string the user edits and the underlying value.
    ///     If `formatter` can't perform the conversion, the text field doesn't
    ///     modify `binding.value`.
    ///     - suffixAction: Optional separate action on suffix icon tap.
    init(
        _ label: String = "",
        labelAccentColor: UIColor? = nil,
        value: Binding<Value>,
        prefix: Icon.Content = .none,
        suffix: Icon.Content = .none,
        prefixContent: String? = nil,
        sufixContent: String? = nil,
        placeholder: String = "",
        state: InputState = .default,
        textContent: UITextContentType? = nil,
        keyboard: UIKeyboardType = .default,
        autocapitalization: UITextAutocapitalizationType = .sentences,
        isAutocompleteEnabled: Bool = false,
        message: Message? = nil,
        messageHeight: Binding<CGFloat> = .constant(0),
        style: InputFieldStyle = .default,
        isFocus: Bool = false,
        suffixColor: Color? = nil,
        formatter: Formatter,
        suffixAction: (() -> Void)? = nil
    ) {
        self.init(
            label,
            labelAccentColor: labelAccentColor,
            value: value,
            prefix: prefix,
            suffix: suffix,
            prefixContent: prefixContent,
            sufixContent: sufixContent,
            placeholder: placeholder,
            state: state,
            textContent: textContent,
            keyboard: keyboard,
            autocapitalization: autocapitalization,
            isAutocompleteEnabled: isAutocompleteEnabled,
            passwordStrength: .empty,
            message: message,
            messageHeight: messageHeight,
            style: style,
            mode: .formatter(formatter: formatter),
            isFocus: isFocus,
            suffixColor: suffixColor,
            suffixAction: suffixAction
        )
    }
}

extension InputField {

    private init(
        _ label: String = "",
        labelAccentColor: UIColor? = nil,
        value: Binding<Value>,
        prefix: Icon.Content = .none,
        suffix: Icon.Content = .none,
        prefixContent: String? = nil,
        sufixContent: String? = nil,
        placeholder: String = "",
        state: InputState = .default,
        textContent: UITextContentType? = nil,
        keyboard: UIKeyboardType = .default,
        autocapitalization: UITextAutocapitalizationType = .sentences,
        isAutocompleteEnabled: Bool = false,
        passwordStrength: PasswordStrengthIndicator.PasswordStrength = .empty,
        message: Message? = nil,
        messageHeight: Binding<CGFloat> = .constant(0),
        style: InputFieldStyle = .default,
        mode: Mode,
        isFocus: Bool = false,
        suffixColor: Color? = nil,
        suffixAction: (() -> Void)? = nil
    ) {
        self.label = label
        self.labelAccentColor = labelAccentColor
        self._value = value
        self.prefix = prefix
        self.suffix = suffix
        self.prefixContent = prefixContent
        self.sufixContent = sufixContent
        self.placeholder = placeholder
        self.state = state
        self.message = message
        self._messageHeight = messageHeight
        self.textContent = textContent
        self.keyboard = keyboard
        self.autocapitalization = autocapitalization
        self.isAutocompleteEnabled = isAutocompleteEnabled
        self.passwordStrength = passwordStrength
        self.style = style
        self.mode = mode
        self.suffixAction = suffixAction
        self.isFocus = isFocus
        self.suffixColor = suffixColor
    }
}

// MARK: - Types
public extension InputField {
    
    struct TextFieldStyle : SwiftUI.TextFieldStyle {
        
        let leadingPadding: CGFloat
        
        public init(leadingPadding: CGFloat = .xSmall) {
            self.leadingPadding = leadingPadding
        }
        
        public func _body(configuration: TextField<Self._Label>) -> some View {
            configuration
                .padding(.leading, leadingPadding)
                .padding(.vertical, .xSmall)
        }
    }
}

// MARK: - Previews
struct InputFieldPreviews: PreviewProvider {

    static let label = "Field label"
    static let longLabel = "Very \(String(repeating: "very ", count: 8))long multiline label"
    static let passwordLabel = "Password label"
    static let value = "Value"
    static let passwordValue = "someVeryLongPasswordValue"
    static let longValue = "\(String(repeating: "very ", count: 15))long value"
    static let placeholder = "Placeholder"
    static let helpMessage = "Help message"
    static let errorMessage = "Error message"
    static let longErrorMessage = "Very \(String(repeating: "very ", count: 8))long error message"

    static var previews: some View {
        PreviewWrapper {
            zuper
            standalone
            storybook
            storybookPassword
            storybookMix
        }
        .padding(.medium)
        .previewLayout(.sizeThatFits)
    }

    static var standalone: some View {
        StateWrapper(initialState: value) { state in
            InputField(label, value: state, prefix: gridIcon, suffix: gridIcon, placeholder: placeholder, state: .default)
        }
    }
    
    static var zuper: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Text("Zuper Input Field", size: .title, weight: .bold)
            
            InputField(label + " prefix icon",value: .constant(""),prefix: gridIcon, prefixContent: "USD", placeholder: "placeholder", message: .none, style: .default)
            
            InputField(label + " sufix icon",value: .constant(""),prefix: .none, suffix:gridIcon, placeholder: "placeholder", message: .none, style: .default, suffixColor: .red)
            
            InputField(label + " prefix text" ,value: .constant(""),prefix: .none, prefixContent: "USD", placeholder: "placeholder", message: .none, style: .default)
            
            InputField(label + " sufix text",value: .constant(""),prefix: .none, sufixContent: "USD", placeholder: "placeholder", message: .none, style: .default)
            
            InputField(label,value: .constant(""),prefix: .none, prefixContent: "USD", placeholder: "placeholder", message: .none, style: .default)
            
            InputField(label,value: .constant(""),prefix: gridIcon, prefixContent: "USD", placeholder: "placeholder", message: .help(helpMessage), style: .default)
            
            InputField(label,value: .constant(""),prefix: gridIcon, prefixContent: "USD", placeholder: "placeholder", message: .error(errorMessage), style: .default)
        }
        .padding()
        .previewDisplayName("Zuper Input Field")
    }

    static var storybook: some View {
        VStack(spacing: .medium) {
            Group {
                inputField(value: "", message: .none)
                inputField(value: "", prefix: .none, message: .help(helpMessage))
                inputField(value: "", suffix: .none, message: .error(errorMessage))
                Separator()
                inputField(value: longValue, prefix: .none, suffix: .none, message: .none)
                inputField(value: value, message: .help(helpMessage))
                inputField(value: value, message: .error(errorMessage))
                Separator()
            }

            Group {
                inputField(value: longValue, prefix: .none, suffix: .none, message: .none, style: .default)
                inputField(value: longValue, prefix: .none, suffix: .none, message: .none, style: .compact)
                inputField(value: "", prefix: .none, suffix: .none, message: .none, style: .compact)
                inputField(value: "", message: .error(errorMessage), style: .compact)
                inputField(value: value, message: .error(errorMessage), style: .compact)
            }
        }
    }

    static var storybookPassword: some View {
        VStack(spacing: .medium) {
            inputField(passwordLabel, value: passwordValue, isSecure: true)
            inputField(passwordLabel, value: "", prefix: .none, placeholder: "Input password", isSecure: true)
            inputField(passwordLabel, value: passwordValue, suffix: .none, isSecure: true, passwordStrength: .weak(title: "Weak"), message: .error("Error message"))
            inputField(passwordLabel, value: passwordValue, prefix: .none, suffix: .none, isSecure: true, passwordStrength: .medium(title: "Medium"), message: .help("Help message"))
            inputField(passwordLabel, value: passwordValue, isSecure: true, passwordStrength: .strong(title: "Strong"))
        }
    }

    static var storybookMix: some View {
        VStack(spacing: .medium) {
            inputField("Empty", value: "", prefix: gridIcon, suffix: gridIcon)
            inputField("Disabled", value: "Disabled Value", prefix: .sfSymbol("info.circle.fill"), suffix: .sfSymbol("info.circle.fill"), state: .disabled)
            inputField("Modified from previous state", value: "Modified value", state: .modified)
            inputField("Focused", value: "Focused / Help", message: .help("Help message"))
            inputField(
                FieldLabelPreviews.longLabel,
                labelAccentColor: .orangeNormal,
                value: longValue,
                message: .error(longErrorMessage)
            )
            inputField("Compact", style: .compact)

            HStack(spacing: .medium) {
                inputField(value: "No label")
            }
        }
    }

    static func inputField(
        _ label: String = label,
        labelAccentColor: UIColor? = nil,
        value: String = value,
        prefix: Icon.Content = gridIcon,
        suffix: Icon.Content = gridIcon,
        placeholder: String = placeholder,
        state: InputState = .default,
        isSecure: Bool = false,
        passwordStrength: PasswordStrengthIndicator.PasswordStrength = .empty,
        message: Message? = nil,
        style: InputFieldStyle = .default
    ) -> some View {
        StateWrapper(initialState: value) { value in
            InputField(
                label,
                labelAccentColor: labelAccentColor,
                value: value,
                prefix: prefix,
                suffix: suffix,
                placeholder: placeholder,
                state: state,
                isSecure: isSecure,
                passwordStrength: passwordStrength,
                message: message,
                style: style
            )
        }
    }
    
    static var snapshot: some View {
        storybook
            .padding(.medium)
    }

    static var snapshotPassword: some View {
        storybookPassword
            .padding(.medium)
    }

    /// Cases added in 4.0.0 (IOS-4997): rows inside a grouped card, as native forms use them.
    static var additions: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Card(contentLayout: .fill, style: .grouped) {
                InputField("Name", value: .constant("Priya Raman"), placeholder: "Required")
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                InputField("Email", value: .constant("priya@"), placeholder: "name@company.com",
                           message: .error("Enter a valid email address."))
                Separator().padding(NativeMetrics.rowSeparatorInsets)
                InputField("Phone", value: .constant(""), placeholder: "Optional")
            }
            Card(contentLayout: .fill, style: .grouped) {
                InputField(value: .constant(""), placeholder: "Job title")
            }
            Card(contentLayout: .fill, style: .grouped) {
                InputField("Access instructions for the field technician", value: .constant("Use the side gate"),
                           placeholder: "Optional")
            }
        }
        .padding(.medium)
    }
}

struct InputFieldLivePreviews: PreviewProvider {

    class UppercaseAlphabetFormatter: Formatter {

        override func string(for obj: Any?) -> String? {
            guard let string = obj as? String else { return nil }

            return string.uppercased()
        }

        override func getObjectValue(
            _ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?,
            for string: String,
            errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?
        ) -> Bool {
            obj?.pointee = string.lowercased() as AnyObject
            return true
        }
    }

    static var previews: some View {
        PreviewWrapper()
        securedWrapper
    }
    
    struct PreviewWrapper: View {

        @State var message: Message? = nil
        @State var textValue = "12"
        @State var intValue = 0

        init() {
            Font.registerZuperFonts()
        }

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: .medium) {
                    Text("Heading", size: .title, weight: .bold)

                    Text("Some text, but also very long and multi-line to test that it works.")

                    InputField(
                        "InputField",
                        value: $textValue,
                        suffix: .email,
                        placeholder: "Placeholder",
                        state: .disabled,
                        message: message,
                        suffixAction: {
                            intValue = 1
                        }
                    )

                    Text("Some text, but also very long and multi-line to test that it works.")

                    VStack(alignment: .leading, spacing: .medium) {
                        Text("InputField uppercasing the input, but not changing projected value:")

                        InputField(
                            value: $textValue,
                            placeholder: "Uppercased",
                            formatter: UppercaseAlphabetFormatter()
                        )

                        Text("Number: \(intValue)")

                        InputField(
                            value: $intValue,
                            placeholder: "Decimal formatter",
                            formatter: formatter
                        )
                    }

                    Spacer(minLength: 0)

                    Button("Change") {
                        switch message {
                            case .none:
                                message = .normal("Secondary label")
                            case .normal:
                                message = .help(
                                    "Help message, but also very long and multi-line to test that it works."
                                )
                            case .help:
                                message = .warning("Warning text")
                            case .warning:
                                message = .error(
                                    "Error message, also very long and multi-line to test that it works."
                                )
                            case .error:
                                message = .none
                        }
                    }
                }
                .animation(.easeOut(duration: 0.25), value: message)
                .padding(.medium)
            }
            .previewDisplayName("Run Live Preview with Input Field")
        }

        let formatter: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            return formatter
        }()
    }

    static var securedWrapper: some View {
        StateWrapper(initialState: "textfield-should-respect-long-password-and-screen-bounds-1234567890") { state in
            VStack(alignment: .leading, spacing: .medium) {
                Text("Secured TextField with long init value", size: .title, weight: .bold)

                InputField(
                    value: state,
                    suffix: .none,
                    textContent: .password,
                    isSecure: true,
                    passwordStrength: validate(password: state.wrappedValue)
                )
            }
            .padding()
            .previewDisplayName("Run Live Preview with Secured Input Field")

        }
    }

    static func validate(password: String) -> PasswordStrengthIndicator.PasswordStrength {
        switch password.count {
            case 0:         return .empty
            case 1...3:     return .weak(title: "Weak")
            case 4...6:     return .medium(title: "Medium")
            default:        return .strong(title: "Strong")
        }
    }
}

struct InputFieldDynamicTypePreviews: PreviewProvider {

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
        StateWrapper(initialState: InputFieldPreviews.value) { state in
            InputField(InputFieldPreviews.label, value: state, prefix: gridIcon, suffix: gridIcon, placeholder: InputFieldPreviews.placeholder, state: .default)
        }
        InputField("Secured", value: .constant(""), placeholder: "Input password", isSecure: true)
    }
}

