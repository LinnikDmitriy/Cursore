//
//  SquadApp.swift
//  Squad
//
//  Created by MacBook on 05.09.2025.
//

import SwiftUI
import SwiftData

@main
struct SquadApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                NavigationStack { SoldierListView() }
                    .tabItem { Label("Особовий/склад", systemImage: "person.3") }

                NavigationStack { PositionListView() }
                    .tabItem { Label("Позиції", systemImage: "mappin.and.ellipse") }

                NavigationStack { AssetTabsView() }  // ← вот здесь
                    .tabItem { Label("Майно", systemImage: "shippingbox") }
            }
            .modelContainer(for: [Soldier.self, Position.self, Asset.self])
        }
    }
}
