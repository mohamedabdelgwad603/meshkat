import Flutter
import UIKit
import UserNotifications
import flutter_local_notifications
#if canImport(AlarmKit)
import AlarmKit
import SwiftUI
#endif

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    // Lets notification action buttons (snooze, enable the Fajr alarm) run Dart code in the background.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = self.registrar(forPlugin: "MishkatAlarmKit") {
      FajrAlarmChannel.register(messenger: registrar.messenger())
    }
    if let registrar = self.registrar(forPlugin: "MishkatSettings") {
      SettingsChannel.register(messenger: registrar.messenger())
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

// Method channel that opens this app's notification settings, or its settings page before iOS 16.
enum SettingsChannel {
  // Registers the "mishkat/settings" channel and answers its calls.
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "mishkat/settings", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "openNotificationSettings" else {
        result(FlutterMethodNotImplemented)
        return
      }
      var address = UIApplication.openSettingsURLString
      if #available(iOS 16.0, *) { address = UIApplication.openNotificationSettingsURLString }
      if let url = URL(string: address) { UIApplication.shared.open(url) }
      result(true)
    }
  }
}

// Method channel used by Dart to schedule Fajr alarms with AlarmKit on iOS 26 and later.
enum FajrAlarmChannel {
  // Registers the "mishkat/alarmkit" channel and answers its calls.
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "mishkat/alarmkit", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      #if canImport(AlarmKit)
      if #available(iOS 26.0, *) {
        handle(call, result)
        return
      }
      #endif
      result(call.method == "isAvailable" ? false : FlutterMethodNotImplemented)
    }
  }

  #if canImport(AlarmKit)
  // Runs one AlarmKit call and reports its result back to Dart.
  @available(iOS 26.0, *)
  private static func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "isAvailable":
      result(true)
    case "requestAuthorization":
      Task { result(await FajrAlarmKit.requestAuthorization()) }
    case "schedule":
      guard let idString = args["id"] as? String, let id = UUID(uuidString: idString),
            let epochMs = args["epochMs"] as? Int else {
        result(FlutterError(code: "bad_args", message: "Missing alarm id or time", details: nil))
        return
      }
      Task {
        do {
          try await FajrAlarmKit.schedule(
            id: id,
            date: Date(timeIntervalSince1970: TimeInterval(epochMs) / 1000),
            title: args["title"] as? String ?? "",
            stopLabel: args["stopLabel"] as? String ?? "",
            sound: args["sound"] as? String ?? "fajr_gentle.caf"
          )
          result(true)
        } catch {
          result(FlutterError(code: "schedule_failed", message: error.localizedDescription, details: nil))
        }
      }
    case "cancelAll":
      FajrAlarmKit.cancelAll()
      result(true)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
  #endif
}

#if canImport(AlarmKit)
// Empty metadata attached to every Fajr alarm.
@available(iOS 26.0, *)
struct FajrAlarmMetadata: AlarmMetadata {}

// Schedules and cancels Fajr alarms with AlarmKit on iOS 26 and later.
@available(iOS 26.0, *)
enum FajrAlarmKit {
  // Asks the user to allow alarms and returns whether they are allowed.
  static func requestAuthorization() async -> Bool {
    switch AlarmManager.shared.authorizationState {
    case .authorized: return true
    case .denied: return false
    case .notDetermined:
      let state = try? await AlarmManager.shared.requestAuthorization()
      return state == .authorized
    @unknown default: return false
    }
  }

  // Schedules a one-time alarm at the given time with the given title, stop label and sound file.
  static func schedule(id: UUID, date: Date, title: String, stopLabel: String, sound: String) async throws {
    let stop = AlarmButton(text: LocalizedStringResource(stringLiteral: stopLabel), textColor: .white, systemImageName: "sun.horizon.fill")
    let alert = AlarmPresentation.Alert(title: LocalizedStringResource(stringLiteral: title), stopButton: stop)
    let attributes = AlarmAttributes<FajrAlarmMetadata>(
      presentation: AlarmPresentation(alert: alert),
      tintColor: Color(red: 0.06, green: 0.24, blue: 0.18)
    )
    let configuration = AlarmManager.AlarmConfiguration<FajrAlarmMetadata>.alarm(
      schedule: .fixed(date),
      attributes: attributes,
      sound: .named(sound)
    )
    _ = try await AlarmManager.shared.schedule(id: id, configuration: configuration)
  }

  // Cancels every alarm this app has scheduled.
  static func cancelAll() {
    for alarm in (try? AlarmManager.shared.alarms) ?? [] {
      try? AlarmManager.shared.cancel(id: alarm.id)
    }
  }
}
#endif
