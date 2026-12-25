//
//  GiftViews.swift
//  Andemos
//
//  Giving a year of Andemos Plus or Family at a sacramental milestone.
//
//  Buying a gift waits on a third party: a gift service that verifies the
//  giver's App Store purchase and returns a single-use code for the
//  recipient (`GiftAvailability`). Until then the page lets a giver choose
//  the occasion, the plan, and the card, and says plainly that gifts open
//  soon — it never takes money for a gift it can't deliver.
//

import SwiftUI

struct GiftAYearView: View {
    @State private var occasion: GiftOccasion = .confirmation
    @State private var tier: MembershipTier = GiftOccasion.confirmation.suggestedTier
    @State private var message = GiftOccasion.confirmation.suggestedMessage

    private let availability = GiftAvailability.current

    var body: some View {
        FormationPage(title: "Give a year") {
            Text("A year of study, for the moments that matter.")
                .font(.andemosSerif(.title2))
                .fixedSize(horizontal: false, vertical: true)

            Text("Godparents, grandparents, sponsors, and friends can give a year of Andemos Plus or Family. It never renews and never charges the person you give it to. Every prayer and the guides to the sacraments are already free for them, always.")
                .andemosSupporting()

            StudyBlock(eyebrow: "The occasion", title: "What are you celebrating?", tint: AndemosColors.brass) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: AndemosSpacing.small)], alignment: .leading, spacing: AndemosSpacing.small) {
                    ForEach(GiftOccasion.allCases) { item in
                        Button {
                            occasion = item
                            tier = item.suggestedTier
                            message = item.suggestedMessage
                        } label: {
                            Label(item.title, systemImage: item.symbolName)
                                .font(.andemos(.subheadline).weight(occasion == item ? .semibold : .regular))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(AndemosSpacing.small)
                                .background(occasion == item ? AndemosColors.brass.opacity(0.18) : AndemosColors.hairline.opacity(0.4),
                                            in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(occasion == item ? .isSelected : [])
                    }
                }
            }

            StudyBlock(eyebrow: "The gift", title: "Which plan?", tint: AndemosColors.brass) {
                VStack(spacing: AndemosSpacing.small) {
                    planRow(.plus, detail: String(localized: "For one person"))
                    // A one-year pass is non-renewing, and Family Sharing
                    // doesn't cover non-renewing subscriptions: the year is
                    // for the person who redeems it.
                    planRow(.family, detail: String(localized: "For the person who redeems it, with the family tracks. Family Sharing applies only to the monthly and annual Family plans."))
                }
            }

            StudyBlock(eyebrow: "The card", title: "A few words", tint: AndemosColors.brass) {
                TextField("Your message", text: $message, axis: .vertical)
                    .lineLimit(3...6)
                    .textFieldStyle(.roundedBorder)
            }

            if availability.canSell {
                // Reached only once the gift service is live and reviewed.
                Text("Gifts are bought in the App Store and arrive as a code you can send or print.")
                    .andemosDisclosure()
            } else {
                Label {
                    Text("Gifts are planned, not yet available. They open once the gift service is live and approved.")
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "clock")
                }
                .font(.andemos(.footnote))
                .opacity(0.8)
            }
        }
    }

    private func planRow(_ option: MembershipTier, detail: String) -> some View {
        Button {
            tier = option
        } label: {
            HStack(spacing: AndemosSpacing.medium) {
                Image(systemName: option.symbolName)
                    .foregroundStyle(AndemosColors.brass)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.title).font(.andemos(.subheadline).weight(.semibold))
                    Text(detail).font(.andemos(.caption)).opacity(0.8)
                }
                Spacer()
                if tier == option {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AndemosColors.brass)
                        .accessibilityHidden(true)
                }
            }
            .padding(AndemosSpacing.small)
            .background(tier == option ? AndemosColors.brass.opacity(0.18) : AndemosColors.hairline.opacity(0.4),
                        in: RoundedRectangle(cornerRadius: 8))
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(tier == option ? .isSelected : [])
    }
}

#Preview {
    NavigationStack { GiftAYearView() }
}
