import SwiftUI
import SwiftData

struct GroupManagerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \GroupModel.sortOrder) private var groups: [GroupModel]

    var body: some View {
        NavigationStack {
            List {
                if groups.isEmpty {
                    ContentUnavailableView(
                        "No Groups",
                        systemImage: "folder",
                        description: Text("Assign a group when editing a scoop.")
                    )
                } else {
                    ForEach(groups) { group in
                        TextField("Group name", text: Binding(
                            get: { group.name },
                            set: { group.name = $0 }
                        ))
                    }
                    .onMove(perform: move)
                    .onDelete(perform: delete)
                }
            }
            .navigationTitle("Groups")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    EditButton()
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var reordered = groups
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, group) in reordered.enumerated() {
            group.sortOrder = index
        }
    }

    private func delete(at offsets: IndexSet) {
        // deleteRule .nullify moves the group's scoops back to Ungrouped.
        for index in offsets {
            modelContext.delete(groups[index])
        }
    }
}
