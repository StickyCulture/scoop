import SwiftUI
import SwiftData

struct GroupPickerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \GroupModel.sortOrder) private var groups: [GroupModel]

    @Binding var selection: GroupModel?
    @State private var search = ""

    private var trimmedSearch: String {
        search.trimmingCharacters(in: .whitespaces)
    }

    private var filtered: [GroupModel] {
        guard !trimmedSearch.isEmpty else { return groups }
        return groups.filter { $0.name.localizedCaseInsensitiveContains(trimmedSearch) }
    }

    private var canCreate: Bool {
        !trimmedSearch.isEmpty &&
        !groups.contains { $0.name.caseInsensitiveCompare(trimmedSearch) == .orderedSame }
    }

    var body: some View {
        List {
            Section {
                Button {
                    selection = nil
                    dismiss()
                } label: {
                    HStack {
                        Text("None")
                        Spacer()
                        if selection == nil {
                            Image(systemName: "checkmark")
                        }
                    }
                }
                .tint(.primary)
            }

            Section {
                ForEach(filtered) { group in
                    Button {
                        selection = group
                        dismiss()
                    } label: {
                        HStack {
                            Text(group.name)
                            Spacer()
                            if selection?.persistentModelID == group.persistentModelID {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                    .tint(.primary)
                }

                if canCreate {
                    Button {
                        create()
                    } label: {
                        Label("Create \"\(trimmedSearch)\"", systemImage: "plus")
                    }
                }
            }
        }
        .navigationTitle("Group")
        .searchable(text: $search, prompt: "Search or create a group")
    }

    private func create() {
        let nextOrder = (groups.map(\.sortOrder).max() ?? -1) + 1
        let group = GroupModel(name: trimmedSearch, sortOrder: nextOrder)
        modelContext.insert(group)
        selection = group
        dismiss()
    }
}
