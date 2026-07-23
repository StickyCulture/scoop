import SwiftData

@Model final class GroupModel {
    var name: String = ""
    var sortOrder: Int = 0

    @Relationship(deleteRule: .nullify, inverse: \ScoopModel.group)
    var scoops: [ScoopModel] = []

    init(name: String, sortOrder: Int = 0) {
        self.name = name
        self.sortOrder = sortOrder
    }
}
