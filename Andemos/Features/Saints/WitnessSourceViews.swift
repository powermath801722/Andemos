//
//  WitnessSourceViews.swift
//  Andemos
//
//  What the sources say of a saint or feast, and two ways to carry it out of
//  the app: into the reader's own Calendar (Apple's editor, so Andemos never
//  asks to see the calendar), and to someone else with the share sheet.
//

import EventKit
import EventKitUI
import SwiftUI

/// The sourced passages for a celebration, each opening on its first
/// paragraph with a Read more, and its citation linked to the source.
struct WitnessSourcesBlock: View {
    let passages: [SourcedQuotation]
    var title: LocalizedStringResource = "Why the Church keeps this day"
    var tint: Color = AndemosColors.accent

    var body: some View {
        if !passages.isEmpty {
            StudyBlock(eyebrow: "In the sources’ own words", title: title, tint: tint) {
                ForEach(passages, id: \.self) { passage in
                    VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                        StudyParagraphs(paragraphs: passage.text.components(separatedBy: "\n\n"))
                        if let url = passage.url {
                            Link(destination: url) {
                                Text(verbatim: "— \(passage.citation)")
                                    .font(.andemos(.footnote))
                                    .underline()
                                    .multilineTextAlignment(.leading)
                            }
                            .tint(tint)
                        }
                    }
                }
                Text("Quoted exactly. The Catholic Encyclopedia was written before 1914, so some of what it calls present practice has since changed.")
                    .andemosDisclosure()
            }
        }
    }
}

/// A feast day as it leaves the app: in a Calendar event or a message.
nonisolated struct FeastDayInvitation: Sendable {
    let title: String
    let monthDay: MonthDay
    /// The first sourced passage, if any, to carry along.
    let passage: SourcedQuotation?

    /// "Saint Agnes — January 21", the passage's first sentences, and its source.
    var shareText: String {
        var lines = [String(localized: "\(title) — \(monthDay.title)")]
        if let passage {
            lines.append(FeastDayInvitation.opening(of: passage.text))
            lines.append("— \(passage.citation)")
            if let url = passage.urlString { lines.append(url) }
        }
        return lines.joined(separator: "\n\n")
    }

    /// The next time this day comes round, on or after `now`.
    func nextDate(after now: Date, calendar: Calendar = .current) -> Date? {
        calendar.nextDate(
            after: calendar.startOfDay(for: now).addingTimeInterval(-1),
            matching: DateComponents(month: monthDay.month, day: monthDay.day),
            matchingPolicy: .nextTime
        )
    }

    /// The first paragraph, cut to about forty words at a sentence's end.
    static func opening(of text: String) -> String {
        let first = text.components(separatedBy: "\n\n").first ?? text
        var words = 0
        var result = ""
        first.enumerateSubstrings(in: first.startIndex..., options: .bySentences) { sentence, _, _, stop in
            guard let sentence else { return }
            result += sentence
            words += sentence.split(whereSeparator: \.isWhitespace).count
            if words >= 40 { stop = true }
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Add to Calendar and Share, side by side.
struct FeastDayActions: View {
    let invitation: FeastDayInvitation
    var tint: Color = AndemosColors.accent

    @State private var isAddingToCalendar = false

    var body: some View {
        HStack(spacing: AndemosSpacing.small) {
            Button {
                isAddingToCalendar = true
            } label: {
                Label("Add to Calendar", systemImage: "calendar.badge.plus")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityHint("Adds this feast day to your calendar every year")
            .accessibilityIdentifier("feast.addToCalendar")

            ShareLink(
                item: invitation.shareText,
                subject: Text(verbatim: invitation.title),
                preview: SharePreview(invitation.title)
            ) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("feast.share")
        }
        .font(.andemos(.body).weight(.semibold))
        .buttonStyle(.bordered)
        .tint(tint)
        .sheet(isPresented: $isAddingToCalendar) {
            FeastDayEventEditor(invitation: invitation)
                .ignoresSafeArea()
        }
    }
}

/// Apple's own event editor, filled in with the feast: all day, every year.
/// It runs outside the app, so Andemos needs no access to the calendar.
private struct FeastDayEventEditor: UIViewControllerRepresentable {
    let invitation: FeastDayInvitation

    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(dismiss: dismiss) }

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let store = EKEventStore()
        let event = EKEvent(eventStore: store)
        event.title = invitation.title
        event.isAllDay = true
        let start = invitation.nextDate(after: Date()) ?? Date()
        event.startDate = start
        event.endDate = start
        event.addRecurrenceRule(EKRecurrenceRule(recurrenceWith: .yearly, interval: 1, end: nil))
        if let passage = invitation.passage {
            event.notes = "\(FeastDayInvitation.opening(of: passage.text))\n\n— \(passage.citation)"
            event.url = passage.url
        }

        let controller = EKEventEditViewController()
        controller.eventStore = store
        controller.event = event
        controller.editViewDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: EKEventEditViewController, context: Context) {}

    final class Coordinator: NSObject, EKEventEditViewDelegate {
        let dismiss: DismissAction
        init(dismiss: DismissAction) { self.dismiss = dismiss }

        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            dismiss()
        }
    }
}
