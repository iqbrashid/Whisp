//
//  AddItemsView.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/9/25.
//

import SwiftUI

struct TaggingItem: Identifiable {
    let id: String
}

struct AddItemsView: View {
    @Binding var store: Store
    @Environment(\.presentationMode) var presentationMode
    @State private var items: [String]
    @State private var newItem: String = ""

    @State private var taggingItem: TaggingItem? = nil
    @State private var tempTags: Set<FoodLabel> = []
    @State private var sessionFoodTags: [String: [String]]
    
    init(store: Binding<Store>) {
        _store = store
        _items = State(initialValue: store.wrappedValue.items)
        _sessionFoodTags = State(initialValue: store.wrappedValue.userFoodTags)
    }

    var body: some View {
        VStack {
            Text("Add items for \(store.name)")
                .font(.headline)
                .padding()

            List {
                ForEach(items, id: \.self) { item in
                    ItemRow(
                        item: item,
                        labels: lookupLabels(for: item),
                        onTag: {
                            taggingItem = TaggingItem(id: item)
                            tempTags = []
                        }
                    )
                }
                .onDelete { indices in
                    items.remove(atOffsets: indices)
                }
                .onDelete { indices in
                    items.remove(atOffsets: indices)
                }
            }
            HStack {
                TextField("Type an item", text: $newItem)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button("Add") {
                    let trimmed = newItem.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    items.append(trimmed)
                    newItem = ""
                }
            }
            .padding()

            Button("Done") {
                store.items = items
                store.userFoodTags = sessionFoodTags // Save tags!
                presentationMode.wrappedValue.dismiss()
            }
            .padding()
        }
        
        .sheet(item: $taggingItem) { taggingItem in
            let itemName = taggingItem.id
            VStack {
                Text("Tag \"\(itemName)\"")
                    .font(.headline)
                    .padding()
                HStack {
                    ForEach(FoodLabel.allCases, id: \.self) { label in
                        Button(action: {
                            if tempTags.contains(label) {
                                tempTags.remove(label)
                            } else {
                                tempTags.insert(label)
                            }
                        }) {
                            Text(label.emoji + " " + label.rawValue)
                                .padding(8)
                                .background(tempTags.contains(label) ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
                .padding()
                Button("Save Tags") {
                    let itemKey = itemName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                    // sessionFoodTags[itemKey] = Array(tempTags)
                    sessionFoodTags[itemKey] = tempTags.map { $0.rawValue }
                    self.taggingItem = nil
                }
                .disabled(tempTags.isEmpty)
                .padding(.top)
                Button("Cancel") {
                    self.taggingItem = nil
                }
                .foregroundColor(.red)
                .padding(.top, 4)
            }
            .padding()
            .presentationDetents([.height(250)])
        }
        
        .navigationBarTitle(store.name, displayMode: .inline)
    }
    
    func lookupLabels(for rawName: String) -> [String] {
        let key = rawName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if let labels = sessionFoodTags[key] {
            return labels // [String]
        }
        if let foodLabelEnums = foodLabels[key] {
            return foodLabelEnums.map { $0.rawValue } // Convert [FoodLabel] -> [String]
        }
        if key.hasSuffix("s") {
            let singular = String(key.dropLast())
            if let labels = sessionFoodTags[singular] {
                return labels
            }
            if let foodLabelEnums = foodLabels[singular] {
                return foodLabelEnums.map { $0.rawValue }
            }
        }
        return []
    }
}

struct ItemRow: View {
    let item: String
    let labels: [String] // <- Just [String]
    let onTag: () -> Void

    var body: some View {
        HStack {
            ForEach(labels, id: \.self) { label in
                Text(label) // Just the label string
                    .font(.caption)
                    .padding(4)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(5)
            }
            if labels.isEmpty {
                Button("Tag", action: onTag)
                    .font(.caption)
                    .padding(4)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(5)
            }
            Text(item)
        }
    }
}
