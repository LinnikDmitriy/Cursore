//
//  AssetStatus.swift
//  Squad
//
//  Created by MacBook on 06.09.2025.
//

import Foundation

enum AssetStatus: String, Codable, CaseIterable, Identifiable {
    case onPosition = "На позиції"
    case repair     = "Ремонт"
    case destroyed  = "Знищено"

    var id: String { rawValue }
}

