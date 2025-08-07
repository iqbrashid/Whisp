//
//  PurchaseListView.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/16/25.
//

import SwiftUI

struct PurchaseListView: View {
    let store: Store

    var body: some View {
        NavigationView {
            List {
                if store.purchaseHistory.isEmpty {
                    Text("No purchases yet for \(store.name).")
                        .italic()
                        .foregroundColor(.gray)
                } else {
                    ForEach(store.purchaseHistory.sorted(by: { $0.date > $1.date })) { purchase in
                        Section(header:
                            Text("Scanned: \(purchase.date, formatter: purchaseDateFormatter)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        ) {
                            ForEach(purchase.items, id: \.self) { item in
                                Text("• \(item)")
                            }
                        }
                    }
                }
            }
            .navigationTitle("\(store.name) Purchases")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

