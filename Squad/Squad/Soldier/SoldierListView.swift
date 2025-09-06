//
//  SoldierListView.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct SoldierListView: View {
    @Environment(\.modelContext) private var ctx
    // Явно указываем корневой тип для сортировки:
    @Query(sort: [SortDescriptor(\Soldier.fullName)]) private var soldiers: [Soldier]

    @State private var showingAdd = false
    @State private var search = ""

    init() {}

    private var filtered: [Soldier] {
        guard !search.isEmpty else { return soldiers }
        return soldiers.filter { $0.fullName.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        Group {
            if filtered.isEmpty {
                ContentUnavailableView(
                    search.isEmpty ? "Немає запису" : "Ничього не знайдено",
                    systemImage: "person.3",
                    description: Text(search.isEmpty ? "Нажми + добавити полііцейського" : "Змініть запит")
                )
            } else {
                List {
                    ForEach(filtered) { s in
                        NavigationLink(destination: SoldierDetailView(soldier: s)) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(s.fullName).font(.headline)
                                Text("Посада: \(s.position)").font(.subheadline)
                                Text("№: \(s.personalNumber)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: delete)
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Особовий склад")
        .searchable(text: $search, prompt: "Пошук по ПІП")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAdd = true } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Добавити поліцейського")
            }
        }
        .sheet(isPresented: $showingAdd) { AddSoldierSheet() }
        .animation(.default, value: filtered)
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets { ctx.delete(filtered[i]) }
        try? ctx.save()
    }
}
