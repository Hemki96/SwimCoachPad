import SwiftUI

struct MultiTimerView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @State private var selectedGroupIndex = 0
    @State private var showingGroupEditor = false
    
    var body: some View {
        VStack(spacing: Constants.Design.sectionSpacing) {
            // Group Tabs/Chips
            if clockManager.isMultiGroup {
                GroupTabsView(
                    groups: clockManager.currentSession?.groups ?? [],
                    selectedIndex: $selectedGroupIndex,
                    onGroupSelected: { index in
                        clockManager.switchGroup(index)
                    }
                )
            }
            
            // Main Timer Display
            BigClockView(clockManager: clockManager)
            
            // Group-specific Controls
            if clockManager.isMultiGroup {
                GroupControlsView(
                    clockManager: clockManager,
                    selectedGroupIndex: selectedGroupIndex
                )
            }
            
            // Main Controls
            TrainingControls(clockManager: clockManager)
        }
        .navigationTitle("Multi-Timer")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingGroupEditor = true
                }) {
                    Image(systemName: "person.3.fill")
                        .font(.title2)
                }
                .accessibilityLabel("Manage groups")
                .accessibilityHint("Double tap to edit group settings")
            }
        }
        .sheet(isPresented: $showingGroupEditor) {
            GroupEditorView(clockManager: clockManager)
        }
        .onAppear {
            // Ensure selected group index matches current group
            selectedGroupIndex = clockManager.currentGroupIndex
        }
        .onChange(of: clockManager.currentGroupIndex) { _, newIndex in
            selectedGroupIndex = newIndex
        }
    }
}

// MARK: - Group Tabs View

struct GroupTabsView: View {
    let groups: [TrainingGroup]
    @Binding var selectedIndex: Int
    let onGroupSelected: (Int) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Constants.Design.componentSpacing) {
                ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
                    GroupChip(
                        group: group,
                        isSelected: index == selectedIndex,
                        isActive: group.isActive
                    ) {
                        selectedIndex = index
                        onGroupSelected(index)
                    }
                }
            }
            .padding(.horizontal, Constants.Design.padding)
        }
        .withGroupTabsAccessibility(
            groups: groups,
            selectedIndex: selectedIndex
        )
    }
}

struct GroupChip: View {
    let group: TrainingGroup
    let isSelected: Bool
    let isActive: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                // Status indicator
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                
                // Group name
                Text(group.name)
                    .titleSmall()
                    .foregroundColor(isSelected ? .white : .textPrimary)
                
                // Active indicator
                if isActive {
                    Image(systemName: "play.circle.fill")
                        .font(.caption)
                        .foregroundColor(isSelected ? .white : .success)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .fill(isSelected ? Color.interactivePrimary : Color.backgroundSecondary)
                    .shadow(
                        color: .black.opacity(isSelected ? Constants.Design.shadowOpacity : 0.1),
                        radius: Constants.Design.shadowRadius,
                        x: Constants.Design.shadowOffset.width,
                        y: Constants.Design.shadowOffset.height
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .withGroupChipAccessibility(
            groupName: group.name,
            isSelected: isSelected,
            isActive: isActive
        )
        .minimumHitTarget()
        .dynamicTypeSupport()
    }
    
    private var statusColor: Color {
        if isActive {
            return .success
        } else if isSelected {
            return .white
        } else {
            return .neutral
        }
    }
}

// MARK: - Group Controls View

struct GroupControlsView: View {
    @ObservedObject var clockManager: TrainingClockManager
    let selectedGroupIndex: Int
    
    var body: some View {
        Card {
            VStack(spacing: Constants.Design.componentSpacing) {
                Text("Group Controls")
                    .titleSmall()
                    .foregroundColor(.textPrimary)
                
                if let group = clockManager.currentGroup {
                    HStack(spacing: Constants.Design.componentSpacing) {
                        // Group Interval Display
                        VStack(spacing: 4) {
                            Text("Interval")
                                .caption()
                                .foregroundColor(.textSecondary)
                            Text("\(group.intervalSec)s")
                                .titleMedium()
                                .foregroundColor(.textPrimary)
                                .accessibilityLabel("Group interval: \(group.intervalSec) seconds")
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Group Status
                        VStack(spacing: 4) {
                            Text("Status")
                                .caption()
                                .foregroundColor(.textSecondary)
                            Text(group.isActive ? "Active" : "Inactive")
                                .titleSmall()
                                .foregroundColor(group.isActive ? .success : .textSecondary)
                                .accessibilityLabel("Group status: \(group.isActive ? "Active" : "Inactive")")
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Group Progress
                        VStack(spacing: 4) {
                            Text("Progress")
                                .caption()
                                .foregroundColor(.textSecondary)
                            Text("\(group.currentSeriesIndex + 1)/\(clockManager.currentSession?.series.count ?? 0)")
                                .titleSmall()
                                .foregroundColor(.textPrimary)
                                .accessibilityLabel("Group progress: series \(group.currentSeriesIndex + 1) of \(clockManager.currentSession?.series.count ?? 0)")
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .withGroupControlsAccessibility(
            groupName: clockManager.currentGroup?.name ?? "Unknown",
            isActive: clockManager.currentGroup?.isActive ?? false
        )
    }
}

// MARK: - Group Editor View

struct GroupEditorView: View {
    @ObservedObject var clockManager: TrainingClockManager
    @Environment(\.dismiss) private var dismiss
    @State private var groups: [TrainingGroup]
    @State private var showingAddGroup = false
    
    init(clockManager: TrainingClockManager) {
        self.clockManager = clockManager
        self._groups = State(initialValue: clockManager.currentSession?.groups ?? [])
    }
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Training Groups")) {
                    ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
                        GroupRowView(
                            group: group,
                            onEdit: {
                                editGroup(at: index)
                            },
                            onDelete: {
                                deleteGroup(at: index)
                            }
                        )
                    }
                    .onMove { from, to in
                        groups.move(fromOffsets: from, toOffset: to)
                    }
                    
                    Button(action: {
                        showingAddGroup = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.success)
                            Text("Add Group")
                                .foregroundColor(.success)
                        }
                    }
                    .accessibilityLabel("Add new training group")
                }
                
                Section(header: Text("Group Settings"), footer: Text("Groups can have different intervals and run in parallel")) {
                    SwimToggle(
                        "Enable Multi-Group",
                        isOn: .constant(groups.count > 1)
                    )
                    .disabled(true)
                    
                    if groups.count > 1 {
                        Text("\(groups.count) groups configured")
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            .navigationTitle("Manage Groups")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveGroups()
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddGroup) {
            AddGroupView { newGroup in
                groups.append(newGroup)
            }
        }
    }
    
    private func editGroup(at index: Int) {
        // TODO: Implement group editing
    }
    
    private func deleteGroup(at index: Int) {
        groups.remove(at: index)
    }
    
    private func saveGroups() {
        if var session = clockManager.currentSession {
            session.groups = groups
            clockManager.loadSession(session)
        }
        dismiss()
    }
}

struct GroupRowView: View {
    let group: TrainingGroup
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(group.name)
                    .titleSmall()
                    .foregroundColor(.textPrimary)
                
                HStack {
                    Text("\(group.intervalSec)s intervals")
                        .caption()
                        .foregroundColor(.textSecondary)
                    
                    if !group.description.isEmpty {
                        Text("•")
                            .caption()
                            .foregroundColor(.textSecondary)
                        
                        Text(group.description)
                            .caption()
                            .foregroundColor(.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundColor(.interactivePrimary)
            }
            .accessibilityLabel("Edit group \(group.name)")
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.danger)
            }
            .accessibilityLabel("Delete group \(group.name)")
        }
        .withGroupRowAccessibility(groupName: group.name)
    }
}

struct AddGroupView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var intervalSec = "60"
    @State private var description = ""
    let onAdd: (TrainingGroup) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Group Information")) {
                    TextField("Group Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    HStack {
                        Text("Interval")
                        Spacer()
                        TextField("Seconds", text: $intervalSec)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                        Text("sec")
                            .foregroundColor(.secondary)
                    }
                    
                    TextField("Description (Optional)", text: $description, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let group = TrainingGroup(
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            intervalSec: Int(intervalSec) ?? 60,
                            description: description.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onAdd(group)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - Accessibility Extensions

extension View {
    func withGroupTabsAccessibility(groups: [TrainingGroup], selectedIndex: Int) -> some View {
        self.accessibilityElement(children: .combine)
        .accessibilityLabel("Training group tabs")
        .accessibilityValue("\(groups.count) groups, group \(selectedIndex + 1) selected")
    }
    
    func withGroupChipAccessibility(groupName: String, isSelected: Bool, isActive: Bool) -> some View {
        self.accessibilityLabel("Group \(groupName)")
        .accessibilityValue("\(isSelected ? "Selected" : "Not selected"), \(isActive ? "Active" : "Inactive")")
        .accessibilityHint("Double tap to switch to this group")
    }
    
    func withGroupControlsAccessibility(groupName: String, isActive: Bool) -> some View {
        self.accessibilityElement(children: .combine)
        .accessibilityLabel("Group controls for \(groupName)")
        .accessibilityValue("Group is \(isActive ? "active" : "inactive")")
    }
    
    func withGroupRowAccessibility(groupName: String) -> some View {
        self.accessibilityElement(children: .combine)
        .accessibilityLabel("Group \(groupName)")
        .accessibilityHint("Swipe left to edit or delete this group")
    }
}

#Preview {
    MultiTimerView(clockManager: {
        let manager = TrainingClockManager()
        manager.createSession(
            name: "Multi-Group Session",
            series: [
                TrainingSeries(label: "Warm-up", repeats: 4, intervalSec: 60),
                TrainingSeries(label: "Main Set", repeats: 8, intervalSec: 90)
            ],
            groups: [
                TrainingGroup(name: "Group A", intervalSec: 60),
                TrainingGroup(name: "Group B", intervalSec: 75)
            ]
        )
        return manager
    }())
}
