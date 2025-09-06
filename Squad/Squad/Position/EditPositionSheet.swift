//
//  EditPositionSheet.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct EditPositionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Bindable var position: Position

    @State private var title = ""
    @State private var location = ""
    @State private var notes = ""

    init(position: Position) {
        self._position = Bindable(wrappedValue: position)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Назва позиції") {
                    TextField("Напр.: Склад №1", text: $title)
                        .onSubmit(save)
                }
                Section("Місцезнаходження") {
                    TextField("Опційно", text: $location)
                        .onSubmit(save)
                }
                Section("Примітка") {
                    TextEditor(text: $notes).frame(minHeight: 100)
                }
            }
            .navigationTitle("Редагування позиції")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Відміна") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти", action: save).disabled(title.trimmed.isEmpty)
                }
            }
            .onAppear {
                title = position.title
                location = position.location ?? ""
                notes = position.notes ?? ""
            }
        }
    }

    private func save() {
        let newTitle = title.trimmed
        guard !newTitle.isEmpty else { return }
        position.title = newTitle
        position.location = location.trimmed.isEmpty ? nil : location.trimmed
        position.notes = notes.trimmed.isEmpty ? nil : notes.trimmed
        try? ctx.save()
        dismiss()
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

