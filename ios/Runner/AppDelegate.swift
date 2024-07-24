import UIKit
import Flutter
import GoogleMaps
import Firebase
import flutter_local_notifications
import workmanager

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
      
    // Set the UNUserNotificationCenter delegate if iOS version is 10.0 or later
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }

    // Configure Firebase
    FirebaseApp.configure()

    // Provide Google Maps API key
    GMSServices.provideAPIKey("AIzaSyC2UOPeXFXjmQ68ahaVaFsjH6t6WLnx8og")

    // Register periodic task for Workmanager
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: "be.tramckrijte.workmanagerExample.iOSBackgroundAppRefresh", frequency: NSNumber(value: 20 * 60))

    // Initialize FlutterLocalNotificationsPlugin with plugin registrant callback
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
      GeneratedPluginRegistrant.register(with: registry)
    }
    
    // Register plugins with GeneratedPluginRegistrant
    GeneratedPluginRegistrant.register(with: self)
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Handle the presentation of notifications while the app is in the foreground
  override func userNotificationCenter(_ center: UNUserNotificationCenter, 
      willPresent notification: UNNotification, 
      withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    completionHandler([.alert, .sound, .badge])
  }
}
