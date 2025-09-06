//
//  EditSoldierSheet.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct EditSoldierSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Bindable var soldier: Soldier

    @State private var fullName = ""
    @State private var position = ""
    @State private var personalNumber = ""

    @State private var showError = false
    @State private var errorMessage = ""

    init(soldier: Soldier) {
        self._soldier = Bindable(wrappedValue: soldier)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("ПІП") {
                    TextField("Призвище Ім'я По-батькові", text: $fullName)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .onSubmit(save)
                }
                Section("Посада") {
                    TextField("Посада", text: $position)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .onSubmit(save)
                }
                Section("Особистий номер") {
                    TextField("Номер", text: $personalNumber)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                        .onSubmit(save)
                }
            }
            .navigationTitle("Редагування")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Відміна") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти", action: save)
                        .disabled(!canSave)
                }
            }
            .onAppear {
                fullName = soldier.fullName
                position = soldier.position
                personalNumber = soldier.personalNumber
            }
            .alert("Не вдалося зберегти", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var canSave: Bool {
        !fullName.trimmed.isEmpty &&
        !position.trimmed.isEmpty &&
        !personalNumber.trimmed.isEmpty
    }

    private func save() {
        let newFullName = fullName.trimmed
        let newPosition  = position.trimmed
        let newPN        = personalNumber.trimmed
        guard !newFullName.isEmpty, !newPosition.isEmpty, !newPN.isEmpty else { return }

        // ВАЖНО: вынести текущий id в константу для использования в #Predicate
        let currentID: UUID = soldier.id

        // Проверка уникальности личного номера среди других бойцов
        do {
            let descriptor = FetchDescriptor<Soldier>(
                predicate: #Predicate { $0.personalNumber == newPN && $0.id != currentID }
            )
            let duplicates = try ctx.fetch(descriptor)
            if !duplicates.isEmpty {
                errorMessage = "Особистий номер уже використовується"
                showError = true
                return
            }
        } catch {
            // Не критично, но можно при необходимости залогировать
        }

        // Применяем изменения
        soldier.fullName = newFullName
        soldier.position = newPosition
        soldier.personalNumber = newPN

        do {
            try ctx.save()
            dismiss()
        } catch {
            errorMessage = "Помилка збереження: \(error.localizedDescription)"
            showError = true
        }
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
