//
//  StoreListView.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/15/25.
//

import SwiftUI

struct StoreListView: View {
    @Binding var stores: [Store]
    @Binding var showPurchasesFor: Store?

    var body: some View {
        List {
            ForEach(stores) { store in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(store.name)
                            .font(.headline)
                        Spacer()
                        Text("\(store.purchaseHistory.count) purchase\(store.purchaseHistory.count == 1 ? "" : "s")")
                            .foregroundColor(.gray)
                            .font(.subheadline)
                    }
                    Text(store.address)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    let miles = store.distance / 1609.34
                    Text(String(format: "%.1f miles away", miles))
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 5)
                .contentShape(Rectangle())
                .onTapGesture {
                    showPurchasesFor = store
                }
            }
            .onDelete { indices in
                stores.remove(atOffsets: indices)
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
}
