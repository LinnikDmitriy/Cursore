//
//  SoldierDetailView.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

struct SoldierDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @State var soldier: Soldier

    @State private var showingEdit = false
    @State private var confirmDelete = false

    init(soldier: Soldier) {
        self._soldier = State(initialValue: soldier)
    }

    var body: some View {
        List {
            Section("Основні данні") {
                LabeledContent("ПІП", value: soldier.fullName)
                LabeledContent("Посада", value: soldier.position)
                LabeledContent("Особистий номер", value: soldier.personalNumber)
            }
        }
        .navigationTitle("Карточка бійця")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Ред.") { showingEdit = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label("Вадалити", systemImage: "trash")
                    }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $showingEdit) { EditSoldierSheet(soldier: soldier) }
        .alert("Видалити поліцейського", isPresented: $confirmDelete) {
            Button("Видалить", role: .destructive) {
                ctx.delete(soldier)
                try? ctx.save()
                dismiss()
            }
            Button("Відміна", role: .cancel) {}
        } message: {
            Text("Не можно видалити")
        }
    }
}
