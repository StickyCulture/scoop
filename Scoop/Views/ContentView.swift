import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var scoops: [ScoopModel]
    @State private var activeScoop: ScoopModel?
    @State private var isEditorPresented = false
    @State private var scoopToEdit: ScoopModel?
    
    var body: some View {
        NavigationSplitView {
            VStack {
                if scoops.isEmpty {
                    Spacer()
                    Text("Add a scoop!")
                    Spacer()
                } else {
                    List(scoops, selection: $activeScoop) { scoop in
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
                }
            }
            .navigationTitle("Scoop")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    ToolbarEditButton(mode: .add, isActive: $isEditorPresented)
                }
            }
            .sheet(isPresented: $isEditorPresented) {
                ScoopEditorView()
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

    private func duplicate(_ scoop: ScoopModel) {
        let copy = ScoopModel(collection: scoop.collection)
        copy.nickname = scoop.nickname + " (copy)"
        copy.instanceFilter = scoop.instanceFilter
        copy.isDevelopment = scoop.isDevelopment
        modelContext.insert(copy)
        scoopToEdit = copy
    }
}



#Preview {
    ContentView()
        .modelContainer(.preview)
}
