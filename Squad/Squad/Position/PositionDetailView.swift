//
//  PositionDetailView.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct PositionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    @State var position: Position
    @State private var editing = false
    @State private var confirmDelete = false

    @Query private var assetsOnPosition: [Asset]

    init(position: Position) {
        self._position = State(initialValue: position)
        // Вынесем id, чтобы использовать в #Predicate
        let currentID = position.id
        self._assetsOnPosition = Query(
            filter: #Predicate { $0.position?.id == currentID },
            sort: [SortDescriptor(\Asset.name)]
        )
    }

    var body: some View {
        List {
            Section("Основне") {
                LabeledContent("Назва", value: position.title)
                LabeledContent("Місцезнаходження", value: position.location ?? "—")
                if let n = position.notes, !n.isEmpty {
                    LabeledContent("Примітка", value: n)
                }
            }

            Section("Майно на позиції") {
                if assetsOnPosition.isEmpty {
                    Text("Немає прив'язаного майна").foregroundStyle(.secondary)
                } else {
                    ForEach(assetsOnPosition) { a in
                        VStack(alignment: .leading, spacing: 6) {
                            // Верхняя строка: Назва + бейдж статуса + кількість справа
                            HStack(alignment: .firstTextBaseline) {
                                Text(a.name).font(.headline)
                                StatusBadge(status: a.status ?? .onPosition) // ← дефолт, если nil
                                Spacer()
                                Text("\(a.quantity)")
                                    .monospacedDigit()
                                    .font(.subheadline)
                            }

                            // Вторая строка: номер + категория
                            HStack(spacing: 12) {
                                Text("№ \(a.number)")
                                Text(a.category.rawValue)
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)

                            // Примітка (если есть)
                            if let note = a.notes, !note.isEmpty {
                                HStack(alignment: .top, spacing: 6) {
                                    Image(systemName: "note.text")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(note)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("Позиція")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { Button("Ред.") { editing = true } }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label("Видалити", systemImage: "trash")
                    }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $editing) { EditPositionSheet(position: position) }
        .alert("Видалити позицію?", isPresented: $confirmDelete) {
            Button("Видалити", role: .destructive) {
                ctx.delete(position); try? ctx.save(); dismiss()
            }
            Button("Скасувати", role: .cancel) {}
        } message: {
            Text("Цю дію неможливо скасувати.")
        }
    }
}

// MARK: - Бейдж статуса

private struct StatusBadge: View {
    let status: AssetStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption2)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
            .accessibilityLabel("Стан: \(status.rawValue)")
    }

    private var color: Color {
        switch status {
        case .onPosition: return .green
        case .repair:     return .orange
        case .destroyed:  return .red
        }
    }
}
