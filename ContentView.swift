//  ContentView.swift

import SwiftUI
import CoreLocation

struct ContentView: View {
    @ObservedObject var storeManager: StoreManager
    @ObservedObject var locationManager: LocationManager   // For user location

    @State private var showScanner = false
    @State private var scannedImages: [UIImage] = []

    var body: some View {
        NavigationView {
            VStack {
                StoreListSection(stores: storeManager.stores)
                Button("Scan Receipt") { showScanner = true }
                    .font(.title2)
                    .padding()

                Button("Show Reminders") {
                    storeManager.refreshReminders(thresholdDays: 0)
                    storeManager.showReminders = true
                }
                .font(.subheadline)
                .padding(.bottom)
            }
            .navigationTitle("Whisp Demo")
            .onAppear {
                storeManager.loadPersistedStores()
                if storeManager.stores.isEmpty {
                    storeManager.injectDemoPurchases()
                }
                storeManager.refreshReminders(thresholdDays: 0)
                locationManager.requestLocation()

                // Schedule notification for demo: 10 seconds after app launch
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { // allow time for reminders to populate
                    storeManager.scheduleReplenishReminders(thresholdDays: 0, customDelay: 10)
                }
            }
            .sheet(isPresented: $showScanner) {
                DocumentScannerView { images in
                    scannedImages = images

                    OCRParser.parseReceiptImages(images) { parsedItems, detectedStoreName in
                        let receiptText = (parsedItems + [detectedStoreName ?? ""]).joined(separator: " ")
                        let userLocation = locationManager.location
                        let stores = storeManager.stores

                        if let storeIndex = assignReceiptToStore(
                            receiptText: receiptText,
                            userLocation: userLocation,
                            stores: stores
                        ) {
                            storeManager.addReceipt(toStoreIndex: storeIndex, items: parsedItems)
                        } else {
                            print("No matching store found for receipt!")
                            // Optionally present a manual store selection here
                        }
                    }
                    showScanner = false
                }
            }
            .sheet(isPresented: $storeManager.showReminders) {
                RemindersView(
                    reminderItems: $storeManager.reminderItems,
                    onMarkBought: { item in storeManager.markItemAsBought(item: item) }
                )
            }
        }
    }
}

struct StoreListSection: View {
    let stores: [Store]
    var body: some View {
        List {
            ForEach(stores) { store in
                Section(header: Text(store.name)) {
                    ForEach(store.purchaseHistory) { purchase in
                        PurchaseHistoryCell(purchase: purchase)
                    }
                }
            }
        }
    }
}

struct PurchaseHistoryCell: View {
    let purchase: Purchase
    var body: some View {
        VStack(alignment: .leading) {
            Text("Purchased on \(purchase.date, formatter: purchaseDateFormatter)")
                .font(.caption)
            ForEach(purchase.items, id: \.self) { item in
                Text(item)
            }
        }
    }
}

let purchaseDateFormatter: DateFormatter = {
    let df = DateFormatter()
    df.dateStyle = .short
    df.timeStyle = .none
    return df
}()
