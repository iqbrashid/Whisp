//
//  GroceryItemRow.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/9/25.
//

import SwiftUI

struct GroceryItemRow: View {
    let item: String
    let labels: [FoodLabel]
    let isEditing: Bool
    @Binding var editedItem: String
    let onCheck: () -> Void
    let onEdit: () -> Void
    var onTag: (() -> Void)? = nil

    var body: some View {
        HStack {
            ForEach(labels, id: \.self) { label in
                Text(label.emoji)
                    .font(.subheadline)
            }
            if labels.isEmpty, let onTag = onTag {
                Button(action: onTag) {
                    Text("Tag")
                        .font(.caption)
                        .padding(4)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(5)
                }
            }
            if isEditing {
                TextField("Edit item", text: $editedItem)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.sentences)
                Button(action: onCheck) {
                    Image(systemName: "checkmark")
                        .foregroundColor(.green)
                }
            } else {
                Text(item)
                Spacer()
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                }
            }
        }
    }
}
