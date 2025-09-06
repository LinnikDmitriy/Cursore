//
//  Soldier.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import Foundation   // для UUID
import SwiftData

@Model
final class Soldier {
    @Attribute(.unique) var id: UUID
    var fullName: String          // ФИО
    var position: String          // Посада
    var personalNumber: String    // Особистий номер
    var note: String

    init(id: UUID = UUID(),
         fullName: String,
         position: String,
         personalNumber: String,
         note: String) {
        self.id = id
        self.fullName = fullName
        self.position = position
        self.personalNumber = personalNumber
        self.note = note
    }
}
