//
//  EventMeetApp.swift
//  EventMeet
//

import SwiftUI
import UserNotifications

@main
struct EventMeetApp: App {
    init() {
        NotificationService.shared.requestPermission()
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
