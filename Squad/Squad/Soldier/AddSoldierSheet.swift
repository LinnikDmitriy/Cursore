//
//  AddSoldierSheet.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct AddSoldierSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    @State private var fullName = ""
    @State private var position = ""
    @State private var personalNumber = ""
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("ПІП") {
                    TextField("Введіть ПІП", text: $fullName)
                }
                Section("Посада") {
                    TextField("Введіть посаду", text: $position)
                }
                Section("Особистий номер") {
                    TextField("Введіть номер", text: $personalNumber)
                }
            }
            .navigationTitle("Новый поліцейський")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Відміна") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти", action: save)
                        .disabled(fullName.isEmpty || position.isEmpty || personalNumber.isEmpty)
                }
            }
        }
    }

    private func save() {
        let s = Soldier(
            fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
            position: position.trimmingCharacters(in: .whitespacesAndNewlines),
            personalNumber: personalNumber.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        ctx.insert(s)
        try? ctx.save()
        dismiss()
    }

}
