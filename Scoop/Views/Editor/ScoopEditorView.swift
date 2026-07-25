import SwiftUI
import SwiftData

struct ScoopEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var allScoops: [ScoopModel]

    var scoop: ScoopModel? = nil
    var onCancel: (() -> Void)? = nil
    private var editorTitle: String {
        scoop == nil ? "Add Scoop" : "Edit Scoop"
    }

    @State var nickName: String = ""
    @State var collectionName: String = ""
    @State var instanceName: String = ""
    @State var isDevelopment: Bool = false
    @State var selectedGroup: GroupModel?

    private func nextSortOrder(in group: GroupModel?) -> Int {
        let siblings = allScoops.filter { $0.group?.persistentModelID == group?.persistentModelID }
        return (siblings.map(\.sortOrder).max() ?? -1) + 1
    }

    private func save() {
        if let scoop {
            // Edit
            scoop.nickname = nickName
            scoop.collection = collectionName
            scoop.instanceFilter = instanceName
            scoop.isDevelopment = isDevelopment
            if scoop.group?.persistentModelID != selectedGroup?.persistentModelID {
                scoop.group = selectedGroup
                scoop.sortOrder = nextSortOrder(in: selectedGroup)
            }
        } else {
            // Add
            let newScoop = ScoopModel(collection: collectionName)
            newScoop.nickname = nickName
            newScoop.instanceFilter = instanceName
            newScoop.isDevelopment = isDevelopment
            newScoop.group = selectedGroup
            newScoop.sortOrder = nextSortOrder(in: selectedGroup)
            modelContext.insert(newScoop)
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Collection", text: $collectionName)
                        .autocorrectionDisabled(true)
                        .autocapitalization(.none)
                    TextField("Name (optional)", text: $nickName)
                }
                Section("Group") {
                    NavigationLink {
                        GroupPickerView(selection: $selectedGroup)
                    } label: {
                        HStack {
                            Text("Group")
                            Spacer()
                            Text(selectedGroup?.name ?? "None")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Section("Filters") {
                    Toggle(isOn: $isDevelopment) {
                        Text("Development")
                    }
                    TextField("Instance", text: $instanceName)
                        .autocorrectionDisabled(true)
                        .autocapitalization(.none)
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(editorTitle)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        withAnimation {
                            save()
                            dismiss()
                        }
                    }
                    // Require a category to save changes.
                    .disabled(
                        collectionName.trimmingCharacters(in: .whitespaces).isEmpty
                    )
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        onCancel?()
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            if let scoop {
                nickName = scoop.nickname
                collectionName = scoop.collection
                instanceName = scoop.instanceFilter
                isDevelopment = scoop.isDevelopment
                selectedGroup = scoop.group
            }
        }
    }
}

#Preview("Add a Scoop") {
    ScoopEditorView(scoop: nil)
        .modelContainer(.preview)
}

#Preview("Add a Scoop") {
    ScoopEditorView(scoop: .init(collection: "my-editor-collection"))
        .modelContainer(.preview)
}
