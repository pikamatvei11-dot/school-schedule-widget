import WidgetKit
import SwiftUI

struct Lesson {
    let name: String
    let start: String
    let end: String
}

let schedule: [[Lesson]] = [
    [
        Lesson(name: "РОВ", start: "08:30", end: "09:05"),
        Lesson(name: "ОБЗР", start: "09:20", end: "09:55"),
        Lesson(name: "Литература", start: "10:10", end: "10:45"),
        Lesson(name: "Алгебра", start: "11:00", end: "11:35"),
        Lesson(name: "География", start: "11:50", end: "12:25"),
        Lesson(name: "Физика", start: "12:35", end: "13:10"),
        Lesson(name: "Физ-ра", start: "13:20", end: "13:55")
    ],
    [
        Lesson(name: "Литература", start: "08:30", end: "09:05"),
        Lesson(name: "Русский язык", start: "09:20", end: "09:55"),
        Lesson(name: "Английский язык", start: "10:10", end: "10:45"),
        Lesson(name: "Физика", start: "11:00", end: "11:35"),
        Lesson(name: "Труд", start: "11:50", end: "12:25"),
        Lesson(name: "Английский язык", start: "12:35", end: "13:10"),
        Lesson(name: "Русский язык", start: "13:20", end: "13:55")
    ],
    [
        Lesson(name: "Информатика", start: "08:30", end: "09:05"),
        Lesson(name: "Химия", start: "09:20", end: "09:55"),
        Lesson(name: "Вероятность", start: "10:10", end: "10:45"),
        Lesson(name: "История", start: "11:00", end: "11:35"),
        Lesson(name: "Русский язык", start: "11:50", end: "12:25"),
        Lesson(name: "Литература", start: "12:35", end: "13:10"),
        Lesson(name: "Алгебра", start: "13:20", end: "13:55")
    ],
    [
        Lesson(name: "Геометрия", start: "08:30", end: "09:05"),
        Lesson(name: "Общество", start: "09:20", end: "09:55"),
        Lesson(name: "Английский язык", start: "10:10", end: "10:45"),
        Lesson(name: "Биология", start: "11:00", end: "11:35"),
        Lesson(name: "История", start: "11:50", end: "12:25"),
        Lesson(name: "География", start: "12:35", end: "13:10"),
        Lesson(name: "Физ-ра", start: "13:20", end: "13:55")
    ],
    [
        Lesson(name: "Алгебра", start: "08:30", end: "09:05"),
        Lesson(name: "Физ-ра", start: "09:20", end: "09:55"),
        Lesson(name: "Химия", start: "10:10", end: "10:45"),
        Lesson(name: "Геометрия", start: "11:00", end: "11:35"),
        Lesson(name: "Физика", start: "11:50", end: "12:25"),
        Lesson(name: "Биология", start: "12:35", end: "13:10"),
        Lesson(name: "Россия — мои Горизонты", start: "13:20", end: "13:55")
    ]
]

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let lesson: Lesson?
    let isSchoolDay: Bool
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        ScheduleEntry(date: .now, lesson: Lesson(name: "Литература", start: "10:10", end: "10:45"), isSchoolDay: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let now = Date()
        var entries: [ScheduleEntry] = []

        for minuteOffset in stride(from: 0, through: 24 * 60, by: 5) {
            if let date = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: now) {
                let info = lessonInfo(at: date)
                entries.append(ScheduleEntry(date: date, lesson: info.lesson, isSchoolDay: info.schoolDay))
            }
        }

        completion(Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now)))
    }

    private func currentEntry() -> ScheduleEntry {
        let info = lessonInfo(at: .now)
        return ScheduleEntry(date: .now, lesson: info.lesson, isSchoolDay: info.schoolDay)
    }

    private func lessonInfo(at date: Date) -> (lesson: Lesson?, schoolDay: Bool) {
        let weekday = Calendar.current.component(.weekday, from: date)
        // Calendar weekday: Sunday=1, Monday=2 ... Friday=6.
        guard (2...6).contains(weekday) else { return (nil, false) }
        let day = weekday - 2
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let time = formatter.string(from: date)

        let lessons = schedule[day]
        for lesson in lessons {
            if time < lesson.end {
                return (lesson, true)
            }
        }
        return (nil, true)
    }
}

struct SchoolScheduleWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.55), Color.purple.opacity(0.35), Color.black.opacity(0.9)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(dayName(entry.date).uppercased())
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    Text(entry.date, style: .date)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.55))
                }

                if !entry.isSchoolDay {
                    Spacer()
                    Text("Уроков сегодня нет")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                    Text("Отдыхай 🎉")
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()
                } else if let lesson = entry.lesson {
                    Text("СЛЕДУЮЩИЙ УРОК")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.55))
                        .padding(.top, 5)

                    Text(lesson.name)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text("\(lesson.start) — \(lesson.end)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.8))

                    Spacer(minLength: 4)

                    Text(relativeText(for: lesson, from: entry.date))
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.75))
                } else {
                    Spacer()
                    Text("Уроков больше нет")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                    Text("До завтра ✨")
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()
                }
            }
            .padding()
        }
        .containerBackground(.clear, for: .widget)
    }

    private func dayName(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }

    private func relativeText(for lesson: Lesson, from date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        guard let start = f.date(from: lesson.start) else { return "" }
        let now = f.date(from: f.string(from: date)) ?? start
        let seconds = start.timeIntervalSince(now)
        if seconds <= 0 { return "Сейчас идёт" }
        return "Начнётся через \(max(1, Int(seconds / 60))) мин"
    }
}

@main
struct SchoolScheduleWidgetBundle: WidgetBundle {
    var body: some Widget {
        SchoolScheduleWidget()
    }
}

struct SchoolScheduleWidget: Widget {
    let kind = "SchoolScheduleWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            SchoolScheduleWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("School Schedule")
        .description("Показывает следующий урок по расписанию.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
