//
//  AssetTabsView.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct AssetTabsView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: [SortDescriptor(\Asset.name)]) private var assets: [Asset]

    @State private var selected: AssetCategory = .drones
    @State private var search = ""
    @State private var showingAdd = false
    @State private var editingItem: Asset? = nil

    init() {}

    private var filtered: [Asset] {
        assets.filter { a in
            a.category == selected &&
            (search.isEmpty ||
             a.name.localizedCaseInsensitiveContains(search) ||
             a.number.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            Picker("Категорія", selection: $selected) {
                ForEach(AssetCategory.allCases) { cat in
                    Text(cat.rawValue).tag(cat)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            List {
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

                ForEach(filtered) { a in
                    HStack {
                        Text(a.name)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(a.number)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(a.quantity)")
                            .monospacedDigit()
                            .frame(width: 80, alignment: .trailing)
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
                        description: Text(search.isEmpty ? "Натисни + щоб додати" : "Спробуй змінити запит")
                    )
                }
            }
        }
        .navigationTitle("Майно взводу")
        .searchable(text: $search, prompt: "Пошук за назвою або номером")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAdd = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingAdd) {
            AddAssetSheet(preselected: selected)   // ← важная строка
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
