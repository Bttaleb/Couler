//
//  SecureTextField.swift
//  Atelier
//
//  UIKit-backed secure text input. Bypasses SwiftUI's SecureField,
//  which has a long-standing bug: when used as the first SecureField
//  in a multi-field form, focus drops after one character regardless
//  of textContentType, autofill settings, layout, or modifier order.
//
//  Use this instead of SecureField on any screen that has more than
//  one password field (Register, Change Password, etc.). Single-field
//  screens like Login can keep using SwiftUI's SecureField.
//

import SwiftUI
import UIKit

struct SecureTextField: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool
    let placeholder: String
    var returnKey: UIReturnKeyType = .default
    var onCommit: () -> Void = {}

    // Styling — matches AuthFormFieldStyle so the field looks identical
    // to the TextField siblings around it.
    var font: UIFont = .systemFont(ofSize: 15, weight: .regular)
    var textColor: UIColor = UIColor(red: 20/255, green: 18/255, blue: 18/255, alpha: 1)
    var placeholderColor: UIColor = UIColor(red: 150/255, green: 142/255, blue: 132/255, alpha: 1)
    var tintColor: UIColor = UIColor(red: 20/255, green: 18/255, blue: 18/255, alpha: 1)

    func makeUIView(context: Context) -> UITextField {
        let tf = UITextField()
        tf.delegate = context.coordinator
        tf.isSecureTextEntry = true

        // CRITICAL: explicitly disable every autofill / suggestion path.
        // Any of these can re-introduce the focus-loss bug.
        tf.textContentType = nil
        tf.autocorrectionType = .no
        tf.autocapitalizationType = .none
        tf.spellCheckingType = .no
        tf.smartDashesType = .no
        tf.smartQuotesType = .no
        tf.smartInsertDeleteType = .no

        tf.font = font
        tf.textColor = textColor
        tf.tintColor = tintColor
        tf.returnKeyType = returnKey
        tf.borderStyle = .none
        tf.backgroundColor = .clear

        tf.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [
                .foregroundColor: placeholderColor,
                .font: font,
            ]
        )

        tf.addTarget(
            context.coordinator,
            action: #selector(Coordinator.editingChanged(_:)),
            for: .editingChanged
        )

        // Stretch horizontally inside whatever container we're put in.
        tf.setContentHuggingPriority(.defaultLow, for: .horizontal)
        tf.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        return tf
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        // Sync text from binding only if it actually differs — avoids
        // resetting the cursor while the user is typing.
        if uiView.text != text {
            uiView.text = text
        }

        // Sync focus state from binding.
        DispatchQueue.main.async {
            if isFocused && !uiView.isFirstResponder {
                uiView.becomeFirstResponder()
            } else if !isFocused && uiView.isFirstResponder {
                uiView.resignFirstResponder()
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: SecureTextField

        init(parent: SecureTextField) {
            self.parent = parent
        }

        @objc func editingChanged(_ sender: UITextField) {
            parent.text = sender.text ?? ""
        }

        func textFieldDidBeginEditing(_ textField: UITextField) {
            if !parent.isFocused {
                DispatchQueue.main.async { self.parent.isFocused = true }
            }
        }

        func textFieldDidEndEditing(_ textField: UITextField) {
            if parent.isFocused {
                DispatchQueue.main.async { self.parent.isFocused = false }
            }
        }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            parent.onCommit()
            return true
        }
    }
}
