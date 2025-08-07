//
//  Store.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/15/25.
//

import Foundation

struct Store: Identifiable, Codable {
    let id: UUID
    let name: String
    let address: String
    let distance: Double
    let latitude: Double
    let longitude: Double
    var isSelected: Bool
    var items: [String]
    var userFoodTags: [String: [String]]
    var purchaseHistory: [Purchase]
}

struct Purchase: Identifiable, Codable {
    let id: UUID
    let date: Date
    let items: [String]
}

struct ReminderItem: Identifiable, Codable, Equatable {
    let id = UUID()
    let name: String
    let lastStore: String
    let lastPurchased: Date

    static func == (lhs: ReminderItem, rhs: ReminderItem) -> Bool {
        lhs.name == rhs.name && lhs.lastStore == rhs.lastStore
    }
}
