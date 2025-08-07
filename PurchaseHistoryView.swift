//
//  PurchaseHistoryView.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/15/25.
//

import SwiftUI

struct PurchaseHistoryView: View {
    let purchase: Purchase

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Scanned: \(purchase.date, formatter: purchaseDateFormatter)")
                .font(.caption)
                .foregroundColor(.gray)
            if !purchase.items.isEmpty {
                ForEach(purchase.items, id: \.self) { item in
                    Text("• \(item)").font(.body)
                }
            } else {
                Text("No items parsed.").italic().foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}
