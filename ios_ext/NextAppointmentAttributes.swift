import ActivityKit
import Foundation

/// البيانات المشتركة بين التطبيق و امتداد الودجت.
/// الملف ده بيتضاف للهدفين معاً، و لازم يفضل بنفس الاسم في الاتنين.
@available(iOS 16.1, *)
public struct NextAppointmentAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var title: String
        public var sectionName: String
        public var startEpochMs: Double
        public var dueEpochMs: Double
        public var isOverdue: Bool

        public init(title: String,
                    sectionName: String,
                    startEpochMs: Double,
                    dueEpochMs: Double,
                    isOverdue: Bool) {
            self.title = title
            self.sectionName = sectionName
            self.startEpochMs = startEpochMs
            self.dueEpochMs = dueEpochMs
            self.isOverdue = isOverdue
        }
    }

    public var appName: String

    public init(appName: String) {
        self.appName = appName
    }
}
