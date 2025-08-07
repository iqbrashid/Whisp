//
//  RemindersView.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/20/25.
//

import SwiftUI

let reminderDateFormatter: DateFormatter = {
    let df = DateFormatter()
    df.dateStyle = .short
    df.timeStyle = .none
    return df
}()

struct RemindersView: View {
    @Binding var reminderItems: [ReminderItem]
    let onMarkBought: (ReminderItem) -> Void

    var body: some View {
        NavigationView {
            List {
                ForEach(reminderItems) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.name)
                                .font(.headline)
                            Text("Store: \(item.lastStore)")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("Last bought: \(item.lastPurchased, formatter: reminderDateFormatter)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button(action: {
                            onMarkBought(item)
                        }) {
                            Image(systemName: "cart.fill.badge.plus")
                            Text("Mark as Bought")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Reminders")
        }
        .onAppear { print("SHEET PRESENTED") }
    }
}
