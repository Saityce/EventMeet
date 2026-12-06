import Foundation
import Combine
import UserNotifications
import UIKit

enum AppNotificationCategory: String, CaseIterable, Identifiable {
    case eventReminder
    case newParticipant
    case eventStatus
    case emergency

    var id: String { rawValue }
}

struct AppNotification: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let body: String
    let category: AppNotificationCategory
    let date: Date
    let isRead: Bool
}

protocol NotificationServicing {
    var notificationsPublisher: AnyPublisher<[AppNotification], Never> { get }
    var badgeCountPublisher: AnyPublisher<Int, Never> { get }
    func requestPermission()
    func registerCategories()
    func scheduleLocal(category: AppNotificationCategory, title: String, body: String, after seconds: TimeInterval)
    func markAllRead()
}

final class NotificationService: NSObject, NotificationServicing, UNUserNotificationCenterDelegate {
    static let shared = NotificationService()

    private let center = UNUserNotificationCenter.current()
    private let notificationsSubject = CurrentValueSubject<[AppNotification], Never>([])
    private let badgeSubject = CurrentValueSubject<Int, Never>(0)

    var notificationsPublisher: AnyPublisher<[AppNotification], Never> { notificationsSubject.eraseToAnyPublisher() }
    var badgeCountPublisher: AnyPublisher<Int, Never> { badgeSubject.eraseToAnyPublisher() }

    func requestPermission() {
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            if granted {
                DispatchQueue.main.async { UIApplication.shared.registerForRemoteNotifications() }
            }
        }
        center.delegate = self
        registerCategories()
    }

    func registerCategories() {
        let reminder = UNNotificationCategory(identifier: AppNotificationCategory.eventReminder.rawValue, actions: [], intentIdentifiers: [], options: .customDismissAction)
        let participant = UNNotificationCategory(identifier: AppNotificationCategory.newParticipant.rawValue, actions: [], intentIdentifiers: [], options: .customDismissAction)
        let status = UNNotificationCategory(identifier: AppNotificationCategory.eventStatus.rawValue, actions: [], intentIdentifiers: [], options: .customDismissAction)
        let emergency = UNNotificationCategory(identifier: AppNotificationCategory.emergency.rawValue, actions: [], intentIdentifiers: [], options: .customDismissAction)
        center.setNotificationCategories([reminder, participant, status, emergency])
    }

    func scheduleLocal(category: AppNotificationCategory, title: String, body: String, after seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.categoryIdentifier = category.rawValue
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        center.add(request)

        // In-app feed için kayıt
        var list = notificationsSubject.value
        list.insert(AppNotification(title: title, body: body, category: category, date: Date(), isRead: false), at: 0)
        notificationsSubject.send(list)
        badgeSubject.send(list.filter { !$0.isRead }.count)
    }

    func markAllRead() {
        let list = notificationsSubject.value.map { n in AppNotification(title: n.title, body: n.body, category: n.category, date: n.date, isRead: true) }
        notificationsSubject.send(list)
        badgeSubject.send(0)
    }

    // UNUserNotificationCenterDelegate
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
}


