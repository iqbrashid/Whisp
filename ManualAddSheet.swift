//
//  ManualAddSheet.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/15/25.
//

import SwiftUI

struct ManualAddSheet: View {
    @Binding var stores: [Store]
    @Binding var isPresented: Bool
    @Binding var selectedStoreID: UUID?
    @Binding var manualItemName: String

    @State private var items: [String] = []

    var selectedStore: Store? {
        stores.first(where: { $0.id == selectedStoreID })
    }

    var body: some View {
        NavigationView {
            VStack {
                Text("Add Items to Store")
                    .font(.headline)
                    .padding(.top)

                List {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                    }
                    .onDelete { indices in
                        items.remove(atOffsets: indices)
                    }
                }

                HStack {
                    TextField("Type an item", text: $manualItemName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    Button("Add") {
                        let trimmed = manualItemName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        items.append(trimmed)
                        manualItemName = ""
                    }
                    .disabled(manualItemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()

                Button("Done") {
                    if let storeID = selectedStoreID,
                       let idx = stores.firstIndex(where: { $0.id == storeID }) {
                        stores[idx].items.append(contentsOf: items)
                    }
                    isPresented = false
                }
                .font(.headline)
                .padding()
            }
            .navigationBarTitle("Manual Add", displayMode: .inline)
        }
    }
}
