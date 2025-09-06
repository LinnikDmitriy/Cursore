//
//  Position.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import Foundation
import SwiftData

@Model
final class Position: Identifiable {
    @Attribute(.unique) var id: UUID
    var title: String
    var location: String?
    var notes: String?

    // ОДНА сторона с @Relationship — на массиве
    @Relationship(inverse: \Asset.position) var assets: [Asset] = []

    init(id: UUID = UUID(), title: String, location: String? = nil, notes: String? = nil) {
        self.id = id
        self.title = title
        self.location = location
        self.notes = notes
    }
}
