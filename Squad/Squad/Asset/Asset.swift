//
//  Asset.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import Foundation
import SwiftData

@Model
final class Asset: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var number: String
    var quantity: Int
    var category: AssetCategory

    // ↓ было non-optional; делаем optional, чтобы старые записи с nil не падали
    var status: AssetStatus?
    var notes: String?

    // ВАЖНО: @Relationship только на массиве в Position; здесь просто ссылка
    var position: Position?

    init(id: UUID = UUID(),
         name: String,
         number: String,
         quantity: Int,
         category: AssetCategory,
         status: AssetStatus? = .onPosition,
         notes: String? = nil,
         position: Position? = nil) {
        self.id = id
        self.name = name
        self.number = number
        self.quantity = max(0, quantity)
        self.category = category
        // даже если кто-то передаст nil — подставим дефолт
        self.status = status ?? .onPosition
        self.notes = notes
        self.position = position
    }
}
