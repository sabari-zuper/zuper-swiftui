import SwiftUI

/// Content for inputs that share common layout with a prefix and suffix.
///
/// Native variant (decision N2): a `tertiarySystemFill` field with a 12 pt continuous radius and no focus
/// ring (the caret takes the tint); a system red / orange outline only for an error / warning message;
/// label colours for text and icons.
struct InputContent<Content: View>: View {

    @Environment(\.idealSize) var idealSize
    @Environment(\.zuperVariant) private var variant

    var prefix: Icon.Content = .none
    var suffix: Icon.Content = .none
    var sufixContent: String? = nil
    var state: InputState = .default
    var message: Message? = nil
    var isPressed: Bool = false
    var isEditing: Bool = false
    var suffixAction: (() -> Void)? = nil
    var suffixColor: Color? = nil
    @ViewBuilder let content: Content
    
    var body: some View {
        HStack(spacing: 0) {
            prefixIcon

            content
                .lineLimit(1)
                .padding(.leading, prefix.isEmpty ? .small : 0)

            if idealSize.horizontal == nil {
                Spacer(minLength: 0)
            }

            TextStrut(.normal)
                .padding(.vertical, Button.Size.default.verticalPadding)

            if let suffixAction = suffixAction {
                suffixIcon
                    .onTapGesture(perform: suffixAction)
                    .accessibility(addTraits: .isButton)
            } else {
                suffixIcon
            }
            sufixContentLabel
        }
        .modifier(InputChrome(isNative: variant == .native, state: state, message: message,
                         zuperBackground: backgroundColor(isPressed: isPressed),
                         zuperOutline: outlineColor(isPressed: isPressed), isPressed: isPressed))
        .disabled(state == .disabled)
    }

    @ViewBuilder var prefixIcon: some View {
        Icon(content: prefix, size: .large)
            .foregroundColor(variant == .native ? Color(uiColor: .secondaryLabel) : prefixColor)
            .padding(.horizontal, .xSmall)
            .accessibility(.inputPrefix)
    }

    @ViewBuilder var suffixIcon: some View {
        Icon(content: suffix, size: .large)
            .foregroundColor(suffixColor ?? (variant == .native ? Color(uiColor: .tertiaryLabel) : defaultSuffixColor))
            .padding(.horizontal, .xSmall)
            .contentShape(Rectangle())
            .accessibility(.inputSuffix)
    }
    
    @ViewBuilder var sufixContentLabel: some View {
         if let sufixContent = self.sufixContent, !sufixContent.isEmpty && self.suffix == .none {
            Text(sufixContent, color: .inkNormal, weight: .regular)
                 .padding(.trailing, 6)
        }
    }
    
    private func backgroundColor(isPressed: Bool) -> Color {
        switch (state, isPressed) {
            case (.disabled, _):        return .cloudLight
            case (.default, true):      return .cloudNormalHover
            case (.default, false):     return .clear
            case (.modified, true):     return .indicoLight
            case (.modified, false):    return .indicoLight.opacity(0.7)
        }
    }

    private var prefixColor: Color {
        switch state {
            case .disabled:             return .cloudDarkActive
            case .modified:             return .indicoDark
            case .default:              return .inkDark
        }
    }

    private var defaultSuffixColor: Color {
        switch state {
            case .disabled:             return .cloudDarkActive
            case .modified:             return .indicoDark
            case .default:              return .inkNormal
        }
    }

    private func outlineColor(isPressed: Bool) -> Color {
        switch (message, state, isEditing) {
            case (.error, _, _):        return .redNormal
            case (.warning, _, _):      return .orangeNormal
            case (.help, _, _):         return .indicoNormal
            case (_, .modified, _):     return .indicoDark
            case (_, .default, true):   return .indicoNormal
            default:                    return .cloudDark
        }
    }
}

// MARK: - Previews
struct InputContentPreviews: PreviewProvider {

    static var previews: some View {
        PreviewWrapper {
            InputContent(prefix: .sfSymbol("exclamationmark.triangle.fill", color: nil), suffix: .sfSymbol("exclamationmark.bubble.circle.fill", color: nil), sufixContent: nil, state: .default) {
                contentPlaceholder
            }
            .padding(.medium)

            InputContent(prefix: .sfSymbol("exclamationmark.triangle.fill", color: nil), suffix: .sfSymbol("exclamationmark.bubble.circle.fill", color: nil), sufixContent: nil, state: .default, message: .error("", icon: .sfSymbol("exclamationmark.circle.fill", color: nil))) {
                contentPlaceholder
            }
            .padding(.medium)
        }
        .previewLayout(.sizeThatFits)
    }
}

/// `.zuper` keeps the exact 3.0.13 modifiers so its pixels match.
private struct InputChrome: ViewModifier {
    let isNative: Bool
    let state: InputState
    let message: Message?
    let zuperBackground: Color
    let zuperOutline: Color
    let isPressed: Bool

    private static let nativeRadius: CGFloat = 12

    func body(content: Content) -> some View {
        if isNative {
            let shape = RoundedRectangle(cornerRadius: Self.nativeRadius, style: .continuous)
            content
                .foregroundColor(state == .disabled ? Color(uiColor: .tertiaryLabel) : Color(uiColor: .label))
                .background(shape.fill(Color(uiColor: state == .disabled ? .quaternarySystemFill
                                                      : isPressed ? .secondarySystemFill : .tertiarySystemFill)))
                .overlay(shape.strokeBorder(nativeOutline, lineWidth: BorderWidth.emphasis))
                .contentShape(shape)
        } else {
            content
                .foregroundColor(state.textColor)
                .background(
                    RoundedRectangle(cornerRadius: BorderRadius.input)
                        .fill(zuperBackground)
                        .animation(.default, value: message)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: BorderRadius.input)
                        .strokeBorder(zuperOutline, lineWidth: BorderWidth.emphasis)
                )
                .contentShape(RoundedRectangle(cornerRadius: BorderRadius.input))
        }
    }

    private var nativeOutline: Color {
        switch message {
        case .error:    return Color(uiColor: .systemRed)
        case .warning:  return Color(uiColor: .systemOrange)
        default:        return .clear
        }
    }
}
