//
//  NotificationService.swift
//  SwiftMind
//
//  Created by uluana_roshina on 02.07.2026.
//
import UserNotifications

final class NotificationService: NotificationServiceProtocol  {
    func scheduleReview(for card: Card) {
        let content = UNMutableNotificationContent()
        content.title = "Review your card"
        content.body = "\(card.question)"
        content.sound = .default
        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: card.nextReviewDate
        )
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )
        let request = UNNotificationRequest(identifier: card.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
        
    }
    func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        
    }
    func cancelReview(for card: Card) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [card.id.uuidString])
    }
}
