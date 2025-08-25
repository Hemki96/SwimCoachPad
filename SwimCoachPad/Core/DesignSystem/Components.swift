import SwiftUI

// MARK: - Primary Button (XXL)
struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    let isEnabled: Bool
    let isLoading: Bool
    
    init(
        _ title: String,
        isEnabled: Bool = true,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isEnabled = isEnabled
        self.isLoading = isLoading
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                }
                
                Text(title)
                    .font(Typography.titleMedium)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64) // XXL size - 48pt minimum for accessibility
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(isEnabled ? Color.interactivePrimary : Color.interactiveDisabled)
            )
        }
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
        .accessibilityHint(isEnabled ? "Double tap to activate" : "Button is disabled")
    }
}

// MARK: - Custom Toggle
struct SwimToggle: View {
    @Binding var isOn: Bool
    let title: String
    let subtitle: String?
    
    init(_ title: String, subtitle: String? = nil, isOn: Binding<Bool>) {
        self.title = title
        self.subtitle = subtitle
        self._isOn = isOn
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .bodyLarge()
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .bodySmall()
                }
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .success))
                .labelsHidden()
        }
        .padding(Constants.Design.padding)
        .background(Color.backgroundSecondary)
        .cornerRadius(Constants.Design.cornerRadius)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(subtitle ?? "")")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityHint("Double tap to toggle")
    }
}

// MARK: - Tag Component
struct Tag: View {
    let text: String
    let color: Color
    let size: TagSize
    
    enum TagSize {
        case small, medium, large
        
        var padding: EdgeInsets {
            switch self {
            case .small:
                return EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8)
            case .medium:
                return EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
            case .large:
                return EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)
            }
        }
        
        var font: Font {
            switch self {
            case .small:
                return Typography.caption
            case .medium:
                return Typography.bodySmall
            case .large:
                return Typography.bodyMedium
            }
        }
    }
    
    init(_ text: String, color: Color = .neutral, size: TagSize = .medium) {
        self.text = text
        self.color = color
        self.size = size
    }
    
    var body: some View {
        Text(text)
            .font(size.font)
            .foregroundColor(.white)
            .padding(size.padding)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color)
            )
            .accessibilityLabel("Tag: \(text)")
    }
}

// MARK: - Card Component
struct Card<Content: View>: View {
    let content: Content
    let padding: EdgeInsets
    let backgroundColor: Color
    
    init(
        padding: EdgeInsets = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16),
        backgroundColor: Color = .backgroundSecondary,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.backgroundColor = backgroundColor
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(backgroundColor)
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
            )
    }
}

// MARK: - Gauge Component
struct SwimGauge: View {
    let value: Double
    let maxValue: Double
    let title: String
    let subtitle: String?
    let color: Color
    
    init(
        value: Double,
        maxValue: Double,
        title: String,
        subtitle: String? = nil,
        color: Color = .success
    ) {
        self.value = value
        self.maxValue = maxValue
        self.title = title
        self.subtitle = subtitle
        self.color = color
    }
    
    private var progress: Double {
        min(max(value / maxValue, 0), 1)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .bodyMedium()
                
                Spacer()
                
                Text("\(Int(value))/\(Int(maxValue))")
                    .monospacedMedium()
            }
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .caption()
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.backgroundTertiary)
                        .frame(height: 8)
                    
                    // Progress bar
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * progress, height: 8)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(Int(value)) of \(Int(maxValue))")
        .accessibilityValue("\(Int(progress * 100))% complete")
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        PrimaryButton("Start Timer") {
            print("Button tapped")
        }
        
        SwimToggle("Auto Start", subtitle: "Automatically start next interval", isOn: .constant(true))
        
        HStack {
            Tag("Active", color: .success)
            Tag("Warning", color: .warning)
            Tag("Error", color: .danger)
        }
        
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Session Progress")
                    .titleSmall()
                
                SwimGauge(
                    value: 7,
                    maxValue: 10,
                    title: "Completed Sets",
                    subtitle: "3 sets remaining"
                )
            }
        }
    }
    .padding()
}
