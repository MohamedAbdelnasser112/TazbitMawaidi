import ActivityKit
import SwiftUI
import WidgetKit

/// شكل الموعد القادم على شاشة القفل و في الجزيرة العلوية.
struct NextAppointmentLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: NextAppointmentAttributes.self) { context in
            LockRow(context: context)
                .padding(14)
                .activityBackgroundTint(Color(red: 0.04, green: 0.05, blue: 0.09))
                .activitySystemActionForegroundColor(Color.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "calendar")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color(red: 0.35, green: 0.60, blue: 1.00))
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    CountdownText(context: context)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.title.isEmpty ? "موعد" : context.state.title)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(context.state.sectionName)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.secondary)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 4)
                }
            } compactLeading: {
                Image(systemName: "calendar")
                    .foregroundStyle(Color(red: 0.35, green: 0.60, blue: 1.00))
            } compactTrailing: {
                CountdownText(context: context)
                    .frame(width: 52)
            } minimal: {
                Image(systemName: "calendar")
                    .foregroundStyle(Color(red: 0.35, green: 0.60, blue: 1.00))
            }
            .keylineTint(Color(red: 0.22, green: 0.48, blue: 0.94))
        }
    }
}

/// صف شاشة القفل.
struct LockRow: View {
    let context: ActivityViewContext<NextAppointmentAttributes>

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.35, green: 0.60, blue: 1.00))
            VStack(alignment: .leading, spacing: 2) {
                Text(context.state.title.isEmpty ? "موعد" : context.state.title)
                    .font(.system(size: 14, weight: .bold))
                    .lineLimit(1)
                Text(context.state.sectionName)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
            }
            Spacer(minLength: 8)
            CountdownText(context: context)
        }
    }
}

/// عدّاد بيتحدّث لوحده من غير ما التطبيق يشتغل.
struct CountdownText: View {
    let context: ActivityViewContext<NextAppointmentAttributes>

    var body: some View {
        if context.state.isOverdue {
            Text("متأخر")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color(red: 1.00, green: 0.45, blue: 0.45))
        } else {
            Text(timerInterval: range, countsDown: true)
                .monospacedDigit()
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.white)
        }
    }

    /// نضمن إن النطاق صحيح دائماً حتى لو البيانات جت متأخرة.
    private var range: ClosedRange<Date> {
        let start = Date(timeIntervalSince1970: context.state.startEpochMs / 1000.0)
        let due = Date(timeIntervalSince1970: context.state.dueEpochMs / 1000.0)
        if start < due {
            return start...due
        }
        return due.addingTimeInterval(-60)...due
    }
}

@main
struct TazbitWidgetBundle: WidgetBundle {
    var body: some Widget {
        NextAppointmentLiveActivity()
    }
}
