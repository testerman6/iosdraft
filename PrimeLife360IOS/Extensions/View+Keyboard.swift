//
//  View+Keyboard.swift
//  PrimeLife360IOS
//
//  Created by Bradley Mansell on 20/09/2025.
//

import SwiftUI
import UIKit

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    /// Adds iOS 26 styled Done button to keyboard - use this on the main view, not individual text fields
    func withKeyboardDoneButton() -> some View {
        self.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    hideKeyboard()
                }
                .font(.system(.body, design: .rounded, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.blue)
                        .shadow(color: .blue.opacity(0.3), radius: 2, x: 0, y: 1)
                )
            }
        }
    }
    
    /// Legacy method - deprecated, use withKeyboardDoneButton() on the main view instead
    @available(*, deprecated, message: "Use withKeyboardDoneButton() on the main view instead of individual text fields")
    func withDoneButton() -> some View {
        // Return self without adding toolbar to prevent multiple Done buttons
        return self
    }
}

// MARK: - iOS 26 Styled Text Field with Done Button
struct ModernTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .font(.system(.body, weight: .medium))
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .font(.system(.body, design: .rounded))
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
            .keyboardType(keyboardType)
        }
    }
}

// MARK: - iOS 26 Styled Number Field with Done Button
struct ModernNumberField: View {
    let title: String
    @Binding var value: Double
    let placeholder: String
    let icon: String
    let unit: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .font(.system(.body, weight: .medium))
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            HStack {
                TextField(placeholder, value: $value, format: .number)
                    .font(.system(.body, design: .rounded))
                    .multilineTextAlignment(.center)
                    .keyboardType(.decimalPad)
                
                if let unit = unit {
                    Text(unit)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
        }
    }
}
