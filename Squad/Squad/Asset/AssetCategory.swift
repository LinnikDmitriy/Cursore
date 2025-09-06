//
//  AssetCategory.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import Foundation

enum AssetCategory: String, Codable, CaseIterable, Identifiable {
    case drones = "Дрони"
    case generators = "Генератори"
    case ecoflow = "EcoFlow"
    case others = "Інше майно"     // ← добавленная категория

    var id: String { rawValue }
}
