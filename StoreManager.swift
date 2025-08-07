//  StoreManager.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/15/25.
//
import Foundation
import UserNotifications

// Assume Store, Purchase, and ReminderItem are defined elsewhere (Store.swift)
class StoreManager: ObservableObject {
    @Published var stores: [Store] = []
    @Published var showReminders: Bool = false
    @Published var reminderItems: [ReminderItem] = []
    private let storageKey = "persistedStoresV1"

    init() {
        loadPersistedStores()
        if stores.isEmpty {
            injectDemoPurchases()
        }
        refreshReminders(thresholdDays: 0)
    }

    // MARK: Persistence
    func saveStores() {
        do {
            let data = try JSONEncoder().encode(stores)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Error saving stores: \(error)")
        }
    }

    func loadPersistedStores() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        do {
            let decoded = try JSONDecoder().decode([Store].self, from: data)
            self.stores = decoded
        } catch {
            print("Error loading stores: \(error)")
        }
    }

    // MARK: Demo Data
    func injectDemoPurchases() {
        stores = [
            Store(
                id: UUID(),
                name: "Trader Joe's",
                address: "2310 Homestead Rd",
                distance: 0,
                latitude: 0,
                longitude: 0,
                isSelected: true,
                items: [],
                userFoodTags: [:],
                purchaseHistory: [
                    Purchase(
                        id: UUID(),
                        date: Date().addingTimeInterval(-8*24*3600),
                        items: ["Milk", "Eggs", "Almonds"]
                    )
                ]
            ),
            Store(
                id: UUID(),
                name: "Costco",
                address: "1601 S El Camino Real",
                distance: 0,
                latitude: 0,
                longitude: 0,
                isSelected: true,
                items: [],
                userFoodTags: [:],
                purchaseHistory: [
                    Purchase(
                        id: UUID(),
                        date: Date().addingTimeInterval(-13*24*3600),
                        items: ["Bananas", "Paper Towels", "Eggs"]
                    )
                ]
            ),
            Store(
                id: UUID(),
                name: "Lucky",
                address: "345 Main St",
                distance: 0,
                latitude: 0,
                longitude: 0,
                isSelected: true,
                items: [],
                userFoodTags: [:],
                purchaseHistory: [
                    Purchase(
                        id: UUID(),
                        date: Date().addingTimeInterval(-10*24*3600),
                        items: ["Bread", "Apples", "Cereal"]
                    )
                ]
            ),
            Store(
                id: UUID(),
                name: "Walmart",
                address: "701 W El Camino Real",
                distance: 0,
                latitude: 0,
                longitude: 0,
                isSelected: true,
                items: [],
                userFoodTags: [:],
                purchaseHistory: [
                    Purchase(
                        id: UUID(),
                        date: Date().addingTimeInterval(-11*24*3600),
                        items: ["Milk", "Apples", "Bananas"]
                    )
                ]
            )
        ]
        saveStores()
    }

    // MARK: Add Receipt (New)
    func addReceipt(toStoreIndex index: Int, items: [String]) {
        guard stores.indices.contains(index), !items.isEmpty else { return }
        let newPurchase = Purchase(id: UUID(), date: Date(), items: items)
        stores[index].purchaseHistory.append(newPurchase)
        saveStores()
        refreshReminders()
    }

    // MARK: Reminders
    func refreshReminders(thresholdDays: Int = 7) {
        let now = Date()
        var latest: [String: (store: String, date: Date)] = [:]
        for store in stores {
            for purchase in store.purchaseHistory {
                for item in purchase.items {
                    if let prev = latest[item], purchase.date > prev.date {
                        latest[item] = (store: store.name, date: purchase.date)
                    } else if latest[item] == nil {
                        latest[item] = (store: store.name, date: purchase.date)
                    }
                }
            }
        }
        let items = latest.compactMap { (item, v) -> ReminderItem? in
            let days = Calendar.current.dateComponents([.day], from: v.date, to: now).day ?? 0
            return days >= thresholdDays ? ReminderItem(name: item, lastStore: v.store, lastPurchased: v.date) : nil
        }
        DispatchQueue.main.async {
            self.reminderItems = items
        }
    }

    func markItemAsBought(item: ReminderItem) {
        if let idx = reminderItems.firstIndex(of: item) {
            reminderItems.remove(at: idx)
        }
        // Optionally update stores, add purchase, etc.
    }

    // MARK: - Notification
    func scheduleReplenishReminders(thresholdDays: Int = 7, customDelay: TimeInterval? = nil) {
        refreshReminders(thresholdDays: thresholdDays)
        guard !reminderItems.isEmpty else { return }
        let content = UNMutableNotificationContent()
        content.title = "Grocery Reminder"
        content.body = "You have items to buy! Tap for your reminder list."
        content.sound = .default
        content.categoryIdentifier = "SHOW_REMINDERS"
        let delay = customDelay ?? 10 // Default: 10s if not set
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
        print("[StoreManager] Notification scheduled in \(delay) sec!")
    }
}
