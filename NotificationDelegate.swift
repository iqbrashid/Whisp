//
//  NotificationDelegate.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/21/25.
//
import Foundation
import UserNotifications
import Combine

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate, ObservableObject {
    static let shared = NotificationDelegate()
    @Published var shouldShowReminders: Bool = false

    func userNotificationCenter(_ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.notification.request.content.categoryIdentifier == "SHOW_REMINDERS" {
            DispatchQueue.main.async {
                self.shouldShowReminders = true
            }
        }
        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
