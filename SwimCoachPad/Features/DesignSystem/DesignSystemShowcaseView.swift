import SwiftUI

struct DesignSystemShowcaseView: View {
    @State private var selectedTab = 0
    @State private var primaryButtonText = "Primary Button"
    @State private var secondaryButtonText = "Secondary Button"
    @State private var toggleValue = false
    @State private var sliderValue: Double = 50
    @State private var selectedColor = "Blue"
    @State private var selectedTypography = "Title"
    @State private var showingColorPicker = false
    @State private var customColor = Color.blue
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Selection
                Picker("Design System", selection: $selectedTab) {
                    Text("Colors").tag(0)
                    Text("Typography").tag(1)
                    Text("Components").tag(2)
                    Text("Interactive").tag(3)
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Tab Content
                TabView(selection: $selectedTab) {
                    colorsTab
                        .tag(0)
                    
                    typographyTab
                        .tag(1)
                    
                    componentsTab
                        .tag(2)
                    
                    interactiveTab
                        .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationTitle("Design System")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var colorsTab: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Semantic Colors
                VStack(alignment: .leading, spacing: 16) {
                    Text("Semantic Colors")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        ColorCard(name: "Success", color: .success, description: "Positive actions, achievements")
                        ColorCard(name: "Warning", color: .warning, description: "Caution, attention needed")
                        ColorCard(name: "Danger", color: .danger, description: "Errors, destructive actions")
                        ColorCard(name: "Neutral", color: .neutral, description: "Default, inactive states")
                    }
                }
                
                // Interactive Colors
                VStack(alignment: .leading, spacing: 16) {
                    Text("Interactive Colors")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        ColorCard(name: "Primary", color: .interactivePrimary, description: "Main actions, buttons")
                        ColorCard(name: "Secondary", color: .interactiveSecondary, description: "Secondary actions")
                        ColorCard(name: "Text Primary", color: .textPrimary, description: "Main text content")
                        ColorCard(name: "Text Secondary", color: .textSecondary, description: "Secondary text")
                    }
                }
                
                // Background Colors
                VStack(alignment: .leading, spacing: 16) {
                    Text("Background Colors")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        ColorCard(name: "Primary", color: .backgroundPrimary, description: "Main background")
                        ColorCard(name: "Secondary", color: .backgroundSecondary, description: "Card backgrounds")
                    }
                }
                
                // Custom Color Picker
                VStack(alignment: .leading, spacing: 16) {
                    Text("Custom Color")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(customColor)
                            .frame(width: 60, height: 60)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray, lineWidth: 1)
                            )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Selected Color")
                                .font(.headline)
                            
                            Text("Tap to change")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button("Change") {
                            showingColorPicker = true
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .sheet(isPresented: $showingColorPicker) {
            ColorPicker("Select Color", selection: $customColor)
                .presentationDetents([.medium])
        }
    }
    
    private var typographyTab: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Typography Styles
                VStack(alignment: .leading, spacing: 16) {
                    Text("Typography Styles")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 16) {
                        TypographyCard(
                            name: "Large Display Timer",
                            sample: "12:34.56",
                            style: Typography.largeDisplayTimer
                        )
                        
                        TypographyCard(
                            name: "Title Large",
                            sample: "Large Title Text",
                            style: Typography.titleLarge
                        )
                        
                        TypographyCard(
                            name: "Title Medium",
                            sample: "Medium Title Text",
                            style: Typography.titleMedium
                        )
                        
                        TypographyCard(
                            name: "Title Small",
                            sample: "Small Title Text",
                            style: Typography.titleSmall
                        )
                        
                        TypographyCard(
                            name: "Body Large",
                            sample: "Large body text for main content",
                            style: Typography.bodyLarge
                        )
                        
                        TypographyCard(
                            name: "Body Medium",
                            sample: "Medium body text for regular content",
                            style: Typography.bodyMedium
                        )
                        
                        TypographyCard(
                            name: "Body Small",
                            sample: "Small body text for secondary content",
                            style: Typography.bodySmall
                        )
                        
                        TypographyCard(
                            name: "Caption",
                            sample: "Caption text for labels and metadata",
                            style: .caption
                        )
                    }
                }
                
                // Font Weights
                VStack(alignment: .leading, spacing: 16) {
                    Text("Font Weights")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 12) {
                        FontWeightCard(text: "Ultra Light", weight: .ultraLight)
                        FontWeightCard(text: "Thin", weight: .thin)
                        FontWeightCard(text: "Light", weight: .light)
                        FontWeightCard(text: "Regular", weight: .regular)
                        FontWeightCard(text: "Medium", weight: .medium)
                        FontWeightCard(text: "Semibold", weight: .semibold)
                        FontWeightCard(text: "Bold", weight: .bold)
                        FontWeightCard(text: "Heavy", weight: .heavy)
                        FontWeightCard(text: "Black", weight: .black)
                    }
                }
            }
            .padding()
        }
    }
    
    private var componentsTab: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Buttons
                VStack(alignment: .leading, spacing: 16) {
                    Text("Buttons")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 16) {
                        HStack {
                            Text("Primary Button")
                                .font(.headline)
                            Spacer()
                        }
                        
                        PrimaryButton(primaryButtonText, isEnabled: true, isLoading: false) {
                            // Action
                        }
                        
                        HStack {
                            Text("Secondary Button")
                                .font(.headline)
                            Spacer()
                        }
                        
                        Button(secondaryButtonText) {
                            // Action
                        }
                        
                        HStack {
                            Text("Disabled Button")
                                .font(.headline)
                            Spacer()
                        }
                        
                        PrimaryButton("Disabled", isEnabled: false, isLoading: false) {
                            // Action
                        }
                        
                        HStack {
                            Text("Loading Button")
                                .font(.headline)
                            Spacer()
                        }
                        
                        PrimaryButton("Loading...", isEnabled: true, isLoading: true) {
                            // Action
                        }
                    }
                }
                
                // Toggle
                VStack(alignment: .leading, spacing: 16) {
                    Text("Toggle")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack {
                        Text("Sample Toggle")
                            .font(.headline)
                        Spacer()
                        Toggle("", isOn: $toggleValue)
                            .labelsHidden()
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                // Tags
                VStack(alignment: .leading, spacing: 16) {
                    Text("Tags")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.adaptive(minimum: 100)), count: 3), spacing: 12) {
                        Tag("Success", color: .success)
                                                  Tag("Warning", color: .warning)
                                                  Tag("Danger", color: .danger)
                                                  Tag("Info", color: .blue)
                                                  Tag("Primary", color: .interactivePrimary)
                                                  Tag("Neutral", color: .neutral)
                    }
                }
                
                // Cards
                VStack(alignment: .leading, spacing: 16) {
                    Text("Cards")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 16) {
                        Card {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Sample Card")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text("This is a sample card component with some content to demonstrate the design.")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Spacer()
                                    Button("Action") {
                                        // Action
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                        
                        Card {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Featured Content")
                                        .font(.headline)
                                    
                                    Text("This card has an icon and different layout")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                            }
                        }
                    }
                }
                
                // Gauge
                VStack(alignment: .leading, spacing: 16) {
                    Text("Gauge")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 16) {
                        Gauge(value: sliderValue, in: 0...100) {
                            Text("Progress")
                        } currentValueLabel: {
                            Text("\(Int(sliderValue))%")
                        }
                        .gaugeStyle(.linearCapacity)
                        .tint(.blue)
                        
                        Slider(value: $sliderValue, in: 0...100)
                            .accentColor(.blue)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
    }
    
    private var interactiveTab: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Interactive Demo
                VStack(alignment: .leading, spacing: 16) {
                    Text("Interactive Demo")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 16) {
                        // Color Selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Select Color Theme")
                                .font(.headline)
                            
                            Picker("Color", selection: $selectedColor) {
                                Text("Blue").tag("Blue")
                                Text("Green").tag("Green")
                                Text("Purple").tag("Purple")
                                Text("Orange").tag("Orange")
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        // Typography Selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Select Typography")
                                .font(.headline)
                            
                            Picker("Typography", selection: $selectedTypography) {
                                Text("Title").tag("Title")
                                Text("Body").tag("Body")
                                Text("Caption").tag("Caption")
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        // Live Preview
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Live Preview")
                                .font(.headline)
                            
                            Card {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Sample Content")
                                        .font(selectedTypography == "Title" ? .title : 
                                              selectedTypography == "Body" ? .body : .caption)
                                        .foregroundColor(selectedColor == "Blue" ? .blue :
                                                        selectedColor == "Green" ? .green :
                                                        selectedColor == "Purple" ? .purple : .orange)
                                    
                                    Text("This text changes based on your selections above. Try different combinations to see how the design system adapts.")
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                    
                                    HStack {
                                        PrimaryButton("Primary Action", isEnabled: true, isLoading: false) {
                                            // Action
                                        }
                                        
                                        Button("Secondary") {
                                            // Action
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Accessibility Demo
                VStack(alignment: .leading, spacing: 16) {
                    Text("Accessibility")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "accessibility")
                                .foregroundColor(.blue)
                            Text("VoiceOver Labels")
                                .font(.headline)
                            Spacer()
                        }
                        
                        Text("All components include proper VoiceOver labels and hints for accessibility.")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Image(systemName: "textformat.size")
                                .foregroundColor(.blue)
                            Text("Dynamic Type")
                                .font(.headline)
                            Spacer()
                        }
                        
                        Text("Typography scales automatically with system font size preferences.")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Image(systemName: "hand.tap")
                                .foregroundColor(.blue)
                            Text("Minimum Hit Targets")
                                .font(.headline)
                            Spacer()
                        }
                        
                        Text("All interactive elements meet the 44pt minimum touch target requirement.")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
    }
}

struct ColorCard: View {
    let name: String
    let color: Color
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(height: 60)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray, lineWidth: 1)
                )
            
            Text(name)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct TypographyCard: View {
    let name: String
    let sample: String
    let style: Font
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Text(sample)
                .font(style)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct FontWeightCard: View {
    let text: String
    let weight: Font.Weight
    
    var body: some View {
        HStack {
            Text(text)
                .font(.body)
                .fontWeight(weight)
            
            Spacer()
            
            Text(weightDescription)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var weightDescription: String {
        switch weight {
        case .ultraLight: return "Ultra Light"
        case .thin: return "Thin"
        case .light: return "Light"
        case .regular: return "Regular"
        case .medium: return "Medium"
        case .semibold: return "Semibold"
        case .bold: return "Bold"
        case .heavy: return "Heavy"
        case .black: return "Black"
        default: return "Regular"
        }
    }
}

#Preview {
    DesignSystemShowcaseView()
}
