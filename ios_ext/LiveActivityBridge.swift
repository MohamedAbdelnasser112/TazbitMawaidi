import ActivityKit
import Flutter
import UIKit

/// جسر بين Dart و ActivityKit. بيتسجّل من AppDelegate.
enum LiveActivityBridge {
    static let channelName = "tazbit/live_activity"
    private static var channel: FlutterMethodChannel?

    static func register(with registry: FlutterPluginRegistry) {
        guard let registrar = registry.registrar(forPlugin: "TazbitLiveActivity") else { return }
        let methodChannel = FlutterMethodChannel(name: channelName,
                                                 binaryMessenger: registrar.messenger())
        channel = methodChannel
        methodChannel.setMethodCallHandler { call, result in
            handle(call, result: result)
        }
    }

    private static func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard #available(iOS 16.2, *) else {
            result(FlutterError(code: "unsupported",
                                message: "Live Activities need iOS 16.2 or newer",
                                details: nil))
            return
        }
        let args = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "start":
            start(args: args, result: result)
        case "update":
            update(args: args, result: result)
        case "end":
            end(result: result)
        case "count":
            result(Activity<NextAppointmentAttributes>.activities.count)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    @available(iOS 16.2, *)
    private static func makeState(_ args: [String: Any]) -> NextAppointmentAttributes.ContentState {
        let start = (args["start"] as? NSNumber)?.doubleValue ?? 0
        let due = (args["due"] as? NSNumber)?.doubleValue ?? 0
        return NextAppointmentAttributes.ContentState(
            title: args["title"] as? String ?? "",
            sectionName: args["section"] as? String ?? "",
            startEpochMs: start,
            dueEpochMs: due,
            isOverdue: args["overdue"] as? Bool ?? false
        )
    }

    @available(iOS 16.2, *)
    private static func start(args: [String: Any], result: @escaping FlutterResult) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            result(FlutterError(code: "disabled",
                                message: "Live Activities are off for this app",
                                details: nil))
            return
        }
        for activity in Activity<NextAppointmentAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
        do {
            let attributes = NextAppointmentAttributes(appName: "تظبيط مواعيدي")
            let content = ActivityContent(state: makeState(args), staleDate: nil)
            let activity = try Activity<NextAppointmentAttributes>.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            result(activity.id)
        } catch {
            result(FlutterError(code: "start_failed",
                                message: error.localizedDescription,
                                details: nil))
        }
    }

    @available(iOS 16.2, *)
    private static func update(args: [String: Any], result: @escaping FlutterResult) {
        let state = makeState(args)
        Task {
            for activity in Activity<NextAppointmentAttributes>.activities {
                await activity.update(ActivityContent(state: state, staleDate: nil))
            }
            result(nil)
        }
    }

    @available(iOS 16.2, *)
    private static func end(result: @escaping FlutterResult) {
        Task {
            for activity in Activity<NextAppointmentAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            result(nil)
        }
    }
}
