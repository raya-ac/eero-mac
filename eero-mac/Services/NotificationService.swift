import Foundation
import UserNotifications

final class NotificationService {

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error {
                print("NotificationService: permission error – \(error)")
            }
        }
    }

    func sendNodeOffline(nodeName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Eero Node Offline"
        content.body = "\(nodeName) appears to be offline."
        content.sound = .default
        scheduleImmediately(content: content, identifier: "node-offline-\(UUID().uuidString)")
    }

    func sendNewDevice(deviceName: String) {
        let content = UNMutableNotificationContent()
        content.title = "New Device Connected"
        content.body = "\(deviceName) has joined the network."
        content.sound = .default
        scheduleImmediately(content: content, identifier: "new-device-\(UUID().uuidString)")
    }

    func sendSpeedTestComplete(download: String, upload: String) {
        let content = UNMutableNotificationContent()
        content.title = "Speed Test Complete"
        content.body = "Download: \(download)  Upload: \(upload)"
        content.sound = .default
        scheduleImmediately(content: content, identifier: "speed-test-\(UUID().uuidString)")
    }

    // MARK: - Private

    private func scheduleImmediately(content: UNMutableNotificationContent, identifier: String) {
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("NotificationService: scheduling error – \(error)")
            }
        }
    }
}
