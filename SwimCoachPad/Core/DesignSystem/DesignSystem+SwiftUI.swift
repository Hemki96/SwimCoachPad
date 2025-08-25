import SwiftUI

extension DesignSystem {
    // SwiftUI-specific extensions
    static func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(PrimaryButtonStyle())
    }
    
    static func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    static func secondaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(SecondaryButtonStyle())
    }
    
    static func toggle(_ isOn: Binding<Bool>, label: String) -> some View {
        Toggle(label, isOn: isOn)
            .toggleStyle(SwitchToggleStyle(tint: .interactivePrimary))
    }
    
    static func tag(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    
    static func gauge(value: Double, total: Double, color: Color) -> some View {
        ProgressView(value: value, total: total)
            .progressViewStyle(LinearProgressViewStyle(tint: color))
            .scaleEffect(x: 1, y: 2, anchor: .center)
    }
}
