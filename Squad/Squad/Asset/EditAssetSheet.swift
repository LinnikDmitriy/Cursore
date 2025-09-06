//
//  EditAssetSheet.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct EditAssetSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Bindable var asset: Asset

    @State private var name = ""
    @State private var number = ""
    @State private var quantity: Int = 1
    @State private var category: AssetCategory = .drones
    @State private var status: AssetStatus = .onPosition   // не-опциональный в UI
    @State private var notes: String = ""

    @Query(sort: [SortDescriptor(\Position.title)]) private var positions: [Position]
    @State private var selectedPositionID: UUID? = nil

    @State private var showError = false
    @State private var errorMessage = ""

    init(asset: Asset) {
        self._asset = Bindable(wrappedValue: asset)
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
                Section("Позиція") {
                    Picker("Позиція", selection: $selectedPositionID) {
                        Text("Без позиції").tag(Optional<UUID>.none)
                        ForEach(positions) { pos in
                            Text(pos.title).tag(Optional(pos.id))
                        }
                    }
                }
                Section("Назва") {
                    TextField("Назва", text: $name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .onSubmit(save)
                }
                Section("Номер") {
                    TextField("Номер", text: $number)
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
            .navigationTitle("Редагування майна")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Відміна") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти", action: save).disabled(!canSave)
                }
            }
            .onAppear {
                name = asset.name
                number = asset.number
                quantity = asset.quantity
                category = asset.category
                status = asset.status ?? .onPosition     // ← FIX: подставляем дефолт
                notes = asset.notes ?? ""
                selectedPositionID = asset.position?.id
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
        let newName = name.trimmed
        let newNumber = number.trimmed
        let newQty = max(0, quantity)
        guard !newName.isEmpty, !newNumber.isEmpty else { return }

        // унікальність номера (крім поточного)
        let currentID = asset.id
        do {
            let descriptor = FetchDescriptor<Asset>(
                predicate: #Predicate { $0.number == newNumber && $0.id != currentID }
            )
            if try !ctx.fetch(descriptor).isEmpty {
                errorMessage = "Такий номер уже використовується іншим записом."
                showError = true
                return
            }
        } catch {}

        // применяем изменения
        asset.name = newName
        asset.number = newNumber
        asset.quantity = newQty
        asset.category = category
        asset.status = status                 // ok: Asset.status опциональный, присваиваем значение
        asset.notes = notes.trimmed.isEmpty ? nil : notes.trimmed
        asset.position = selectedPositionID.flatMap { id in positions.first(where: { $0.id == id }) }

        do { try ctx.save(); dismiss() }
        catch {
            errorMessage = "Помилка збереження: \(error.localizedDescription)"
            showError = true
        }
    }
}

private extension String { var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) } }
