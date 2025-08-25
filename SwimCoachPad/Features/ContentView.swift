//
//  ContentView.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Welcome Header
                    VStack(spacing: 16) {
                        Image(systemName: "figure.pool.swim")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("SwimCoachPad")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Professionelles Schwimmtraining für iPad")
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        
                        // Quick Status
                        HStack(spacing: 20) {
                            StatusCard(
                                icon: "person.3",
                                title: "Athletes",
                                value: "10",
                                color: .blue
                            )
                            
                            StatusCard(
                                icon: "calendar",
                                title: "Sessions",
                                value: "6",
                                color: .green
                            )
                            
                            StatusCard(
                                icon: "flag.filled.and.flag.crossed",
                                title: "Meets",
                                value: "4",
                                color: .orange
                            )
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    
                    // Main Features
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Trainings-Tools")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                            NavigationLink(destination: TrainingClockView()) {
                                FeatureCard(
                                    icon: "stopwatch",
                                    title: "Training Clock",
                                    subtitle: "Interval training with large timer display",
                                    description: "Create timed training sessions with multiple series and groups. Perfect for interval training.",
                                    color: .blue
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: StopWatchView()) {
                                FeatureCard(
                                    icon: "timer",
                                    title: "StopWatch",
                                    subtitle: "Multi-athlete timing & splits",
                                    description: "Time multiple athletes simultaneously with split tracking and performance analysis.",
                                    color: .green
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: MeetModeView()) {
                                FeatureCard(
                                    icon: "flag.filled.and.flag.crossed",
                                    title: "Meet Mode",
                                    subtitle: "Competition timing & results",
                                    description: "Official competition timing with race results, splits, and performance tracking.",
                                    color: .orange
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: AnalysisView()) {
                                FeatureCard(
                                    icon: "chart.bar.doc.horizontal",
                                    title: "Analysis",
                                    subtitle: "Reports & analytics",
                                    description: "Generate detailed reports, analyze performance trends, and export data.",
                                    color: .purple
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal)
                    }
                    
                    // Management Tools
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Verwaltung")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                            NavigationLink(destination: AthletesView()) {
                                FeatureCard(
                                    icon: "person.3",
                                    title: "Athleten",
                                    subtitle: "Team verwalten",
                                    description: "Athleten hinzufügen, bearbeiten und organisieren. Bahnzuweisungen und Leistungsdaten verwalten.",
                                    color: .red
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: DesignSystemShowcaseView()) {
                                FeatureCard(
                                    icon: "paintbrush",
                                    title: "Design System",
                                    subtitle: "View components",
                                    description: "Explore the design system components, colors, and typography used throughout the app.",
                                    color: .pink
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal)
                    }
                    

                    
                    Spacer(minLength: 40)
                }
                .padding(.vertical)
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemGroupedBackground))
        }
    }
}

struct StatusCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

struct FeatureCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let description: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(color)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}



#Preview {
    ContentView()
}
