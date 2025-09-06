//
//  PositionListView.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct PositionListView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: [SortDescriptor(\Position.title)]) private var positions: [Position]

    @State private var search = ""
    @State private var showingAdd = false

    init() {}

    private var filtered: [Position] {
        guard !search.isEmpty else { return positions }
        return positions.filter {
            $0.title.localizedCaseInsensitiveContains(search) ||
            ($0.location?.localizedCaseInsensitiveContains(search) ?? false)
        }
    }

    var body: some View {
        Group {
            if filtered.isEmpty {
                ContentUnavailableView(
                    search.isEmpty ? "Позицій немає" : "Нічого не знайдено",
                    systemImage: "mappin.and.ellipse",
                    description: Text(search.isEmpty ? "Натисни + щоб додати позицію" : "Змініть запит пошуку")
                )
            } else {
                List {
                    ForEach(filtered) { p in
                        NavigationLink(destination: PositionDetailView(position: p)) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(p.title).font(.headline)
                                if let loc = p.location, !loc.isEmpty {
                                    Text(loc).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete(perform: delete)
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Позиції")
        .searchable(text: $search, prompt: "Пошук за назвою/місцем")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAdd = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingAdd) { AddPositionSheet() }
        .animation(.default, value: filtered)
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets { ctx.delete(filtered[i]) }
        try? ctx.save()
    }
}
