//
//  AthletesView.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import SwiftUI

struct AthletesView: View {
    @StateObject private var viewModel = AthletesViewModel()
    @State private var showingAddAthlete = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Bar
                searchAndFilterBar
                
                if viewModel.isLoading {
                    loadingView
                } else if viewModel.athletes.isEmpty {
                    emptyStateView
                } else {
                    athletesList
                }
            }
            .navigationTitle("Athletes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddAthlete = true }) {
                        Image(systemName: "plus")
                            .font(.title2)
                    }
                    .accessibilityLabel("Add new athlete")
                }
            }
            .sheet(isPresented: $showingAddAthlete) {
                AddAthleteView { newAthlete in
                    Task {
                        await viewModel.addAthlete(newAthlete)
                    }
                }
            }
            .onAppear {
                Task {
                    await viewModel.loadAthletes()
                }
            }
        }
    }
    
    private var searchAndFilterBar: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search athletes...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                
                if !viewModel.searchText.isEmpty {
                    Button(action: { viewModel.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            // Lane Group Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(
                        title: "All",
                        isSelected: viewModel.selectedLaneGroup == nil
                    ) {
                        Task {
                            await viewModel.filterByLaneGroup(nil)
                        }
                    }
                    
                    ForEach(uniqueLaneGroups, id: \.self) { group in
                        FilterChip(
                            title: group,
                            isSelected: viewModel.selectedLaneGroup == group
                        ) {
                            Task {
                                await viewModel.filterByLaneGroup(group)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            
            Text("Loading athletes...")
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.3")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Athletes Found")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Add your first athlete to get started")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("Add Athlete") {
                showingAddAthlete = true
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private var athletesList: some View {
        List {
            ForEach(filteredAthletes) { athlete in
                AthleteDetailRow(athlete: athlete)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.loadAthletes()
        }
    }
    
    private var filteredAthletes: [Athlete] {
        var filtered = viewModel.athletes
        
        // Apply search filter
        if !viewModel.searchText.isEmpty {
            filtered = filtered.filter { athlete in
                athlete.name.localizedCaseInsensitiveContains(viewModel.searchText) ||
                athlete.code.localizedCaseInsensitiveContains(viewModel.searchText) ||
                (athlete.notes?.localizedCaseInsensitiveContains(viewModel.searchText) ?? false)
            }
        }
        
        // Apply lane group filter
        if let selectedGroup = viewModel.selectedLaneGroup {
            filtered = filtered.filter { $0.laneGroup == selectedGroup }
        }
        
        return filtered.sorted { $0.name < $1.name }
    }
    
    private var uniqueLaneGroups: [String] {
        Array(Set(viewModel.athletes.compactMap { $0.laneGroup })).sorted()
    }
}

struct AthleteDetailRow: View {
    let athlete: Athlete
    @State private var isExpanded = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Athlete Info
            Button(action: { isExpanded.toggle() }) {
                HStack(spacing: 16) {
                    // Avatar
                    Circle()
                        .fill(avatarColor)
                        .frame(width: 50, height: 50)
                        .overlay(
                            Text(athlete.code)
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        )
                    
                    // Basic Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(athlete.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 12) {
                            if let laneGroup = athlete.laneGroup {
                                Label(laneGroup, systemImage: "person.3")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            if let year = athlete.year {
                                Label("\(year)", systemImage: "calendar")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Expand/Collapse indicator
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Expanded Details
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    // Performance Stats
                    HStack(spacing: 20) {
                        StatItem(
                            icon: "stopwatch",
                            title: "Best Time",
                            value: "1:23.45",
                            color: .blue
                        )
                        
                        StatItem(
                            icon: "chart.line.uptrend.xyaxis",
                            title: "Improvement",
                            value: "+2.3s",
                            color: .green
                        )
                        
                        StatItem(
                            icon: "flag.filled.and.flag.crossed",
                            title: "Races",
                            value: "12",
                            color: .orange
                        )
                    }
                    
                    // Notes
                    if let notes = athlete.notes, !notes.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Notes")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                            
                            Text(notes)
                                .font(.body)
                                .foregroundColor(.primary)
                        }
                    }
                    
                    // Quick Actions
                    HStack(spacing: 12) {
                        Button("View Performance") {
                            // TODO: Navigate to performance view
                        }
                        .buttonStyle(.bordered)
                        
                        Button("Edit") {
                            // TODO: Navigate to edit view
                        }
                        .buttonStyle(.bordered)
                        
                        Spacer()
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.top, 8)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
    
    private var avatarColor: Color {
        let colors: [Color] = [.blue, .green, .orange, .purple, .red, .pink]
        let index = abs(athlete.id.hashValue) % colors.count
        return colors[index]
    }
}

struct StatItem: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color.blue : Color(.systemGray5))
                )
                .foregroundColor(isSelected ? .white : .primary)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AddAthleteView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var code = ""
    @State private var laneGroup = ""
    @State private var year = ""
    @State private var notes = ""
    
    let onSave: (Athlete) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Basic Information")) {
                    TextField("Full Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Code (3 letters)", text: $code)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: code) { _, newValue in
                            code = newValue.uppercased().prefix(3).description
                        }
                }
                
                Section(header: Text("Group & Year")) {
                    TextField("Lane Group (e.g., A, B, C)", text: $laneGroup)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Birth Year", text: $year)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)
                }
                
                Section(header: Text("Additional Information")) {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Athlete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let athlete = Athlete(
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            code: code.trimmingCharacters(in: .whitespacesAndNewlines),
                            laneGroup: laneGroup.isEmpty ? nil : laneGroup.trimmingCharacters(in: .whitespacesAndNewlines),
                            year: Int(year),
                            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(athlete)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || 
                             code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    AthletesView()
}
