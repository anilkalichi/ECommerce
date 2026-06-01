import Foundation
import UIKit
import UserNotifications

#if canImport(FirebaseCore) && canImport(FirebaseMessaging)
import FirebaseCore
import FirebaseMessaging
#endif

extension Notification.Name {
    static let didReceiveOrderDeepLink = Notification.Name("didReceiveOrderDeepLink")
}

final class NotificationManager: NSObject {
    static let shared = NotificationManager()

    private override init() {}

    func configure(application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        #if canImport(FirebaseCore) && canImport(FirebaseMessaging)
        Messaging.messaging().delegate = self
        #endif
        requestPermission(application: application)
    }

    func requestPermission(application: UIApplication) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error {
                print("Notification auth error: \(error.localizedDescription)")
                return
            }
            print("Notifications granted: \(granted)")
            guard granted else { return }
            DispatchQueue.main.async {
                application.registerForRemoteNotifications()
            }
        }
    }

    func handleNotificationTap(userInfo: [AnyHashable: Any]) {
        guard
            let deepLink = userInfo["deep_link"] as? String,
            let orderID = extractOrderID(from: deepLink)
        else { return }

        NotificationCenter.default.post(
            name: .didReceiveOrderDeepLink,
            object: nil,
            userInfo: ["orderID": orderID]
        )
    }

    private func extractOrderID(from deepLink: String) -> String? {
        guard let url = URL(string: deepLink) else { return nil }
        return url.lastPathComponent.isEmpty ? nil : url.lastPathComponent
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let userInfo = notification.request.content.userInfo
        #if canImport(FirebaseCore) && canImport(FirebaseMessaging)
        Messaging.messaging().appDidReceiveMessage(userInfo)
        #endif
        completionHandler([.banner, .badge, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        #if canImport(FirebaseCore) && canImport(FirebaseMessaging)
        Messaging.messaging().appDidReceiveMessage(userInfo)
        #endif
        handleNotificationTap(userInfo: userInfo)
        completionHandler()
    }
}

#if canImport(FirebaseCore) && canImport(FirebaseMessaging)
extension NotificationManager: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken else { return }
        print("FCM token: \(fcmToken)")
        // Send token to backend.
    }
}
#endif
