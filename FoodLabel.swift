//
//  FoodLabel.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/9/25.
//

import Foundation

enum FoodLabel: String, CaseIterable, Codable {
    case fresh = "Fresh"
    case organic = "Organic"
    case local = "Local"
    case processed = "Processed"

    var emoji: String {
        switch self {
        case .fresh: return "🟢"
        case .organic: return "🌱"
        case .local: return "🏠"
        case .processed: return "🏭"
        }
    }
}

let foodLabels: [String: [FoodLabel]] = [
    "broccoli": [.fresh, .local],
    "milk": [.fresh, .local],
    "organic eggs": [.organic, .fresh],
    "chips": [.processed],
    "apples": [.fresh, .local, .organic],
    "bread": [.processed],
    "banana": [.fresh, .local],
]
