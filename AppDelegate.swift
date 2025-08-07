//
//  AppDelegate.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/20/25.
//
// AppDelegate.swift
import UIKit
import UserNotifications

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    var storeManager: StoreManager? // Will be set by WhispApp

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let center = UNUserNotificationCenter.current()
        center.delegate = self

        // Register category for tapping notification
        let category = UNNotificationCategory(
            identifier: "SHOW_REMINDERS",
            actions: [],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        center.setNotificationCategories([category])
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
            print("Notification permissions granted: \(granted)")
        }
        print("[AppDelegate] Registered notification category SHOW_REMINDERS")
        return true
    }

    // Called when notification is tapped
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        if response.notification.request.content.categoryIdentifier == "SHOW_REMINDERS" {
            print("[AppDelegate] Notification tapped. Setting showReminders to true")
            DispatchQueue.main.async {
                self.storeManager?.showReminders = true
            }
        }
        completionHandler()
    }
}
