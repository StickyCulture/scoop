import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var scoops: [ScoopModel]
    @Query(sort: \GroupModel.sortOrder) private var groups: [GroupModel]
    @State private var activeScoop: ScoopModel?
    @State private var isEditorPresented = false
    @State private var isGroupManagerPresented = false
    @State private var scoopToEdit: ScoopModel?

    var body: some View {
        NavigationSplitView {
            VStack {
                if scoops.isEmpty {
                    Spacer()
                    Text("Add a scoop!")
                    Spacer()
                } else {
                    List(selection: $activeScoop) {
                        ForEach(nonEmptyGroups) { group in
                            Section(group.name) {
                                scoopRows(in: group)
                            }
                        }
                        if !ungroupedScoops.isEmpty {
                            if nonEmptyGroups.isEmpty {
                                Section {
                                    scoopRows(in: nil)
                                }
                            } else {
                                Section("Ungrouped") {
                                    scoopRows(in: nil)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Scoop")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    ToolbarEditButton(mode: .add, isActive: $isEditorPresented)
                }
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isGroupManagerPresented = true
                    } label: {
                        Image(systemName: "folder")
                    }
                }
            }
            .sheet(isPresented: $isEditorPresented) {
                ScoopEditorView()
            }
            .sheet(isPresented: $isGroupManagerPresented) {
                GroupManagerView()
            }
            .sheet(item: $scoopToEdit) { scoop in
                ScoopEditorView(scoop: scoop, onCancel: {
                    modelContext.delete(scoop)
                })
                .interactiveDismissDisabled()
            }
        } detail: {
            if let activeScoop {
                ScoopView(scoop: activeScoop)
            }
        }
    }

    @ViewBuilder
    private func scoopRows(in group: GroupModel?) -> some View {
        ForEach(scoops(in: group)) { scoop in
            NavigationLink(value: scoop) {
                HStack {
                    if scoop.isDevelopment {
                        DevChipView()
                    }
                    Text(scoop.title)
                }
            }
            .swipeActions(edge: .trailing) {
                Button("Delete", role: .destructive) {
                    modelContext.delete(scoop)
                }
                Button("Duplicate") {
                    duplicate(scoop)
                }
                .tint(.blue)
            }
        }
        .onMove { source, destination in
            move(source, to: destination, in: group)
        }
    }

    private var nonEmptyGroups: [GroupModel] {
        groups.filter { !scoops(in: $0).isEmpty }
    }

    private var ungroupedScoops: [ScoopModel] {
        scoops(in: nil)
    }

    private func scoops(in group: GroupModel?) -> [ScoopModel] {
        scoops
            .filter { $0.group?.persistentModelID == group?.persistentModelID }
            .sorted { ($0.sortOrder, $0.title) < ($1.sortOrder, $1.title) }
    }

    private func move(_ source: IndexSet, to destination: Int, in group: GroupModel?) {
        var items = scoops(in: group)
        items.move(fromOffsets: source, toOffset: destination)
        for (index, scoop) in items.enumerated() {
            scoop.sortOrder = index
        }
    }

    private func nextSortOrder(in group: GroupModel?) -> Int {
        (scoops(in: group).map(\.sortOrder).max() ?? -1) + 1
    }

    private func duplicate(_ scoop: ScoopModel) {
        let copy = ScoopModel(collection: scoop.collection)
        copy.nickname = scoop.nickname + " (copy)"
        copy.instanceFilter = scoop.instanceFilter
        copy.isDevelopment = scoop.isDevelopment
        copy.group = scoop.group
        copy.sortOrder = nextSortOrder(in: scoop.group)
        modelContext.insert(copy)
        scoopToEdit = copy
    }
}



#Preview {
    ContentView()
        .modelContainer(.preview)
}
