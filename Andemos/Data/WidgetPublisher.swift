//
//  WidgetPublisher.swift
//  Andemos
//
//  Writes what the widgets show — two weeks of liturgical days and today's
//  practice count — into the App Group, then asks WidgetKit to redraw.
//

import Foundation
import WidgetKit

extension AndemosWidgetSnapshot {
    /// How far ahead the widgets can show the day without the app running.
    static let daysAhead = 14

    /// Builds and saves the snapshot from the reader's store and calendar.
    static func publish(from environment: AppEnvironment, at now: Date = Date(), calendar: Calendar = .current) {
        let start = calendar.startOfDay(for: now)
        let liturgical = environment.liturgicalCalendar
        let days: [Day] = (0..<daysAhead).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start),
                  let day = liturgical.day(for: date)
            else { return nil }
            let saint = SaintLibrary.witness(for: day, date: date, calendar: calendar)
            return Day(
                date: date,
                title: day.primaryCelebration?.title ?? day.title,
                season: day.season.title,
                colorName: day.themeColor.rawValue,
                colorTitle: day.themeColor.title,
                saintName: saint?.name,
                saintEpithet: saint?.epithet
            )
        }

        let practices = (try? environment.practiceEngine.dailyPractices(on: now)) ?? []
        let snapshot = AndemosWidgetSnapshot(
            days: days,
            practiceDay: start,
            practicesDone: practices.count(where: \.isCompleted),
            practicesTotal: practices.count,
            remainingPractices: practices.filter { !$0.isCompleted }.prefix(3).map(\.habit.title)
        )
        guard snapshot != load() else { return }
        snapshot.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
