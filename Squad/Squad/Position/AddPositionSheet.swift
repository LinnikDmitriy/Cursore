//
//  AddPositionSheet.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import Foundation
import SwiftUI
import SwiftData

struct AddPositionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    @State private var title = ""
    @State private var location = ""
    @State private var notes = ""

    init() {}

    var body: some View {
        NavigationStack {
            Form {
                Section("Назва позиції") {
                    TextField("Напр.: Склад №1", text: $title)
                        .onSubmit(save)
                }
                Section("Місце / кімната / сектор") {
                    TextField("Опційно", text: $location)
                        .onSubmit(save)
                }
                Section("Примітка") {
                    TextEditor(text: $notes).frame(minHeight: 100)
                }
            }
            .navigationTitle("Нова позиція")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Відміна") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти", action: save).disabled(title.trimmed.isEmpty)
                }
            }
        }
    }

    private func save() {
        let p = Position(
            title: title.trimmed,
            location: location.trimmed.isEmpty ? nil : location.trimmed,
            notes: notes.trimmed.isEmpty ? nil : notes.trimmed
        )
        guard !p.title.isEmpty else { return }
        ctx.insert(p)
        try? ctx.save()
        dismiss()
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
