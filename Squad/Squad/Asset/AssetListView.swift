//
//  AssetListView.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//
import SwiftUI
import SwiftData

struct AssetListView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: [SortDescriptor(\Asset.name)]) private var assets: [Asset]

    @State private var selected: AssetCategory = .drones
    @State private var search = ""
    @State private var showingAdd = false
    @State private var editingItem: Asset? = nil

    init() {}

    private var filtered: [Asset] {
        assets.filter { a in
            a.category == selected && (
                search.isEmpty ||
                a.name.localizedCaseInsensitiveContains(search) ||
                a.number.localizedCaseInsensitiveContains(search) ||
                (a.position?.title.localizedCaseInsensitiveContains(search) ?? false)
            )
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            // Сегментированные вкладки категорий
            Picker("Категорія", selection: $selected) {
                ForEach(AssetCategory.allCases) { cat in
                    Text(cat.rawValue).tag(cat)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            List {
                // Заголовок «таблицы»
                Section {
                    HStack {
                        Text("Назва").font(.caption).foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("Номер").font(.caption).foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("Кількість").font(.caption).foregroundStyle(.secondary)
                            .frame(width: 80, alignment: .trailing)
                    }
                }

                // Строки
                ForEach(filtered) { a in
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(a.name).font(.headline)
                                StatusBadge(status: a.status ?? .onPosition) // дефолт если nil
                            }
                            HStack(spacing: 12) {
                                Text("№ \(a.number)")
                                if let pos = a.position {
                                    Text("Позиція: \(pos.title)")
                                }
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)

                            if let n = a.notes, !n.isEmpty {
                                HStack(spacing: 6) {
                                    Image(systemName: "note.text").font(.caption)
                                    Text(n).font(.caption)
                                }
                                .foregroundStyle(.secondary)
                            }
                        }
                        Spacer(minLength: 8)
                        Text("\(a.quantity)")
                            .monospacedDigit()
                            .frame(width: 60, alignment: .trailing)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { editingItem = a }
                    .contextMenu {
                        Button("Редагувати") { editingItem = a }
                        Button("Видалити", role: .destructive) {
                            ctx.delete(a); try? ctx.save()
                        }
                    }
                }
                .onDelete(perform: delete)
            }
            .listStyle(.insetGrouped)
            .overlay {
                if filtered.isEmpty {
                    ContentUnavailableView(
                        search.isEmpty ? "Немає записів у категорії \"\(selected.rawValue)\"" : "Нічого не знайдено",
                        systemImage: "shippingbox",
                        description: Text(search.isEmpty ? "Натисни + щоб додати запис" : "Спробуй змінити запит")
                    )
                }
            }
        }
        .navigationTitle("Майно взводу")
        .searchable(text: $search, prompt: "Пошук за назвою, номером або позицією")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAdd = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingAdd) {
            AddAssetSheet(preselected: selected) // важно: передаём текущую категорию
        }
        .sheet(item: $editingItem) { asset in
            EditAssetSheet(asset: asset)
        }
        .animation(.default, value: selected)
        .animation(.default, value: filtered)
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets { ctx.delete(filtered[i]) }
        try? ctx.save()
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
    }

    private var color: Color {
        switch status {
        case .onPosition: return .green
        case .repair:     return .orange
        case .destroyed:  return .red
        }
    }
}
