//
//  AddAssetSheet.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct AddAssetSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    @State private var name = ""
    @State private var number = ""
    @State private var quantity: Int = 1
    @State private var category: AssetCategory
    @State private var status: AssetStatus = .onPosition
    @State private var notes: String = ""

    @Query(sort: [SortDescriptor(\Position.title)]) private var positions: [Position]
    @State private var selectedPositionID: UUID? = nil   // ← позиция выбирается всегда

    @State private var showError = false
    @State private var errorMessage = ""

    init(preselected: AssetCategory) {
        _category = State(initialValue: preselected)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Категорія") {
                    Picker("Категорія", selection: $category) {
                        ForEach(AssetCategory.allCases) { c in
                            Text(c.rawValue).tag(c)
                        }
                    }
                    .pickerStyle(.menu)
                }
                Section("Стан") {
                    Picker("Стан", selection: $status) {
                        ForEach(AssetStatus.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                // ВАЖНО: показываем и сохраняем позицию ВСЕГДА
                Section("Позиція") {
                    Picker("Позиція", selection: $selectedPositionID) {
                        Text("Без позиції").tag(Optional<UUID>.none)
                        ForEach(positions) { pos in
                            Text(pos.title).tag(Optional(pos.id))
                        }
                    }
                }
                Section("Назва") {
                    TextField("Напр.: Аптечка ІФАК", text: $name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .onSubmit(save)
                }
                Section("Номер") {
                    TextField("Інвентарний / серійний", text: $number)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                        .onSubmit(save)
                }
                Section("Кількість") {
                    Stepper(value: $quantity, in: 0...100000) {
                        Text("\(quantity)").monospacedDigit()
                    }
                }
                Section("Примітка") {
                    TextEditor(text: $notes).frame(minHeight: 90)
                }
            }
            .navigationTitle("Нове майно")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Відміна") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти", action: save).disabled(!canSave)
                }
            }
            .alert("Не вдалося зберегти", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: { Text(errorMessage) }
        }
    }

    private var canSave: Bool {
        !name.trimmed.isEmpty && !number.trimmed.isEmpty && quantity >= 0
    }

    private func save() {
        let nm = name.trimmed
        let nb = number.trimmed
        let q  = max(0, quantity)
        guard !nm.isEmpty, !nb.isEmpty else { return }

        // унікальність номера
        do {
            let descriptor = FetchDescriptor<Asset>(predicate: #Predicate { $0.number == nb })
            if try !ctx.fetch(descriptor).isEmpty {
                errorMessage = "Такий номер уже використовується."
                showError = true
                return
            }
        } catch {}

        // позиция сохраняется всегда (может быть nil)
        let pos = selectedPositionID.flatMap { id in positions.first(where: { $0.id == id }) }

        let a = Asset(
            name: nm,
            number: nb,
            quantity: q,
            category: category,
            status: status,
            notes: notes.trimmed.isEmpty ? nil : notes.trimmed,
            position: pos
        )

        ctx.insert(a)
        do { try ctx.save(); dismiss() }
        catch {
            errorMessage = "Помилка збереження: \(error.localizedDescription)"
            showError = true
        }
    }
}

private extension String { var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) } }
