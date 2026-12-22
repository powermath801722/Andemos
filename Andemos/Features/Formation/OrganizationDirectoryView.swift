//
//  OrganizationDirectoryView.swift
//  Andemos
//
//  A searchable, filterable directory of real Catholic organizations, shared by
//  Formation 05 (Charity) and 06 (Mission). Andemos has no partnership with any of
//  them; every screen says so.
//

import SwiftUI

struct OrganizationDirectoryView: View {
    let area: CatholicOrganization.Area
    let theme: FormationTheme

    @State private var query = OrganizationQuery()

    private var organizations: [CatholicOrganization] {
        OrganizationDirectory.organizations(in: area)
    }

    private var results: [CatholicOrganization] {
        OrganizationDirectory.search(query, in: organizations)
    }

    /// Only offer filters that match at least one organization in this area.
    private var focusOptions: [OutreachFocus] {
        OutreachFocus.allCases.filter { focus in organizations.contains { $0.focus.contains(focus) } }
    }

    var body: some View {
        FormationPage(title: "Organizations") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: theme.title,
                title: area == .charity ? "Catholic charities" : "Catholic missions",
                subtitle: "\(organizations.count) organizations, described from their own public materials.",
                symbol: area == .charity ? "building.2" : "globe.americas"
            )

            filters

            if results.isEmpty {
                ContentUnavailableView(
                    "No organizations match",
                    systemImage: "line.3.horizontal.decrease.circle",
                    description: Text("Try removing a filter or a search word.")
                )
            } else {
                Text("\(results.count) of \(organizations.count)")
                    .andemosEyebrow()
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(results) { organization in
                        NavigationLink {
                            OrganizationDetailView(organization: organization, theme: theme)
                        } label: {
                            OrganizationRow(organization: organization, tint: theme.tint)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .searchable(text: $query.text, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Search by name, place, or work")
    }

    private var filters: some View {
        // Wrapped, so every filter is in view without scrolling sideways.
        FlowLayout(spacing: AndemosSpacing.small) {
                Menu {
                    Picker("Focus", selection: $query.focus) {
                        Text("Any focus").tag(OutreachFocus?.none)
                        ForEach(focusOptions) { focus in
                            Label(focus.title, systemImage: focus.symbolName).tag(Optional(focus))
                        }
                    }
                } label: {
                    FormationChip(
                        text: query.focus.map { .verbatim($0.title) } ?? "Focus",
                        symbol: query.focus?.symbolName ?? "line.3.horizontal.decrease",
                        tint: theme.tint,
                        isSelected: query.focus != nil
                    )
                }

                Menu {
                    Picker("Region", selection: $query.region) {
                        Text("Anywhere").tag(OutreachRegion?.none)
                        ForEach(OutreachRegion.allCases) { region in
                            Text(region.title).tag(Optional(region))
                        }
                    }
                } label: {
                    FormationChip(
                        text: query.region.map { .verbatim($0.title) } ?? "Region",
                        symbol: "globe",
                        tint: theme.tint,
                        isSelected: query.region != nil
                    )
                }

                Menu {
                    Picker("Take part", selection: $query.engagement) {
                        Text("Any way").tag(Engagement?.none)
                        ForEach(Engagement.allCases) { engagement in
                            Label(engagement.title, systemImage: engagement.symbolName).tag(Optional(engagement))
                        }
                    }
                } label: {
                    FormationChip(
                        text: query.engagement.map { .verbatim($0.title) } ?? "Take part",
                        symbol: query.engagement?.symbolName ?? "hand.raised",
                        tint: theme.tint,
                        isSelected: query.engagement != nil
                    )
                }

                if !query.isEmpty {
                    Button {
                        query = OrganizationQuery()
                    } label: {
                        FormationChip(text: "Clear", symbol: "xmark", tint: AndemosColors.mutedInk)
                    }
                    .buttonStyle(.plain)
                }
        }
    }
}

/// A summary row for one organization.
struct OrganizationRow: View {
    let organization: CatholicOrganization
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            OrganizationMonogram(name: organization.name, tint: tint)

            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text(organization.name)
                    .font(.andemos(.body).weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text("Since \(organization.founded) · \(organization.basedIn)")
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                HStack(spacing: AndemosSpacing.small) {
                    ForEach(organization.focus.prefix(3)) { focus in
                        Image(systemName: focus.symbolName)
                            .font(.andemos(.caption))
                            .foregroundStyle(tint)
                            .accessibilityLabel(focus.title)
                    }
                    Text(organization.focus.prefix(2).map(\.title).joined(separator: " · "))
                        .font(.andemos(.caption).weight(.medium))
                        .foregroundStyle(tint)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Initials in a tinted tile, standing in for a logo Andemos does not reproduce.
struct OrganizationMonogram: View {
    let name: String
    let tint: Color
    var size: CGFloat = 44

    private var initials: String {
        let words = name
            .split(whereSeparator: { $0 == " " || $0 == "—" || $0 == "-" })
            .filter { word in
                guard let first = word.first else { return false }
                return first.isUppercase
            }
        return words.prefix(2).compactMap { $0.first.map(String.init) }.joined()
    }

    var body: some View {
        Text(initials)
            .font(.custom(AndemosTypeface.serifFamily, fixedSize: size * 0.36).weight(.semibold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: size * 0.27))
            .accessibilityHidden(true)
    }
}

struct OrganizationDetailView: View {
    let organization: CatholicOrganization
    let theme: FormationTheme

    var body: some View {
        FormationPage(title: organization.name) {
            HStack(alignment: .top, spacing: AndemosSpacing.standard) {
                OrganizationMonogram(name: organization.name, tint: theme.tint, size: 64)
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text(organization.area == .charity ? "Charity" : "Mission").andemosEyebrow()
                    Text(organization.name)
                        .font(.andemosSerif(.title))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Text(organization.summary).andemosBody()

            Label("Since \(organization.founded) · \(organization.basedIn)", systemImage: "mappin.and.ellipse")
                .font(.andemos(.subheadline).weight(.medium))
                .foregroundStyle(.secondary)

            // Facts, not controls: plain lines, so nothing looks tappable
            // that isn't.
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Label(organization.focus.map(\.title).formatted(.list(type: .and)), systemImage: "square.grid.2x2")
                Label(organization.regions.map(\.title).formatted(.list(type: .and)), systemImage: "globe")
            }
            .font(.andemos(.subheadline))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)

            StudyBlock(eyebrow: "How to take part", title: "Ways to help", tint: theme.tint) {
                // Each way to help opens the organization's own site, where
                // giving, prayer requests, and volunteering actually happen.
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(organization.engagement) { engagement in
                        Link(destination: organization.website) {
                            HStack {
                                Label(engagement.title, systemImage: engagement.symbolName)
                                    .font(.andemos(.body).weight(.medium))
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.andemos(.footnote).weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(AndemosSpacing.medium)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(theme.tint.opacity(0.06), in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                            .contentShape(RoundedRectangle(cornerRadius: AndemosRadius.small))
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Opens \(organization.host)")
                    }
                }
            }

            Link(destination: organization.website) {
                Label("Visit \(organization.host)", systemImage: "globe")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.standard)
                    .background(theme.tint, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                    .foregroundStyle(.white)
            }

            OrganizationDisclosureLine()
        }
    }
}
