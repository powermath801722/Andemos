//
//  FaithStagesView.swift
//  Andemos
//
//  Learn › Growing in faith, age by age: a guide for parents and catechists.
//  Free, like everything to do with prayer and the sacraments.
//

import SwiftUI

struct FaithStagesView: View {
    @State private var stage: FaithStage = .littleOnes

    var body: some View {
        FormationPage(title: "Age by age") {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("Growing in faith, age by age")
                    .font(.system(.title2, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                Text("For parents and catechists. Nothing is locked; you decide.")
                    .andemosSupporting()
            }

            StudyStatusNote()

            Picker("Stage", selection: $stage) {
                ForEach(FaithStage.allCases) { stage in
                    Text(stage.title).tag(stage)
                }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier("stages.picker")

            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Label(stage.title, systemImage: stage.symbolName)
                    .font(.system(.title2, design: .serif))
                Text(stage.ages).font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
                Label(FaithStage.agesAreSuggestions, systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(stage.milestone).andemosSupporting()
            }

            section("Prayer", items: stage.prayer, symbol: "hands.and.sparkles")
            section("Scripture", items: stage.scripture, symbol: "book")
            section("The Mass", items: stage.mass, symbol: "building.columns")
            section("The Church’s teaching", items: stage.teaching, symbol: "text.book.closed")
            section("In Andemos", items: stage.inAndemos, symbol: "sparkles")

            StudyBlock(eyebrow: "Every child’s path", title: "Not every child follows this order", tint: AndemosColors.brass) {
                StudyBulletList(items: FaithStage.otherPaths, tint: AndemosColors.brass)
            }

            StudyBlock(eyebrow: "How to use this guide", title: "Readiness, not ratings", tint: AndemosColors.brass) {
                StudyBulletList(items: FaithStage.principles, tint: AndemosColors.brass)
            }

            StudyBlock(eyebrow: "Read the sources", title: "Where this comes from", tint: AndemosColors.brass) {
                StudySourcesList(sources: FaithStage.sources, tint: AndemosColors.brass)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About this guide", title: "About this guide") {
                    AndemosInfoSection("What it shows", symbol: "figure.and.child.holdinghands",
                        "Where a child might begin with prayer, Scripture, the Mass, and the Church’s teaching — stage by stage, sacrament by sacrament.")
                    AndemosInfoSection("Every path is welcome", symbol: "point.topleft.down.to.point.bottomright.curvepath",
                        "The stages follow the most common path in the Latin Church. Many children’s paths differ, and every one is welcome.")
                    AndemosInfoSection("Readiness, not ratings", symbol: "lock.open",
                        "Nothing is locked, and you decide.")
                    AndemosInfoWhy(.graceIsNotAScore, "A child’s faith grows at its own pace. Andemos suggests a path and never grades one.")
                }
            }
        }
    }

    private func section(_ title: LocalizedStringResource, items: [String], symbol: String) -> some View {
        StudyBlock(eyebrow: nil, title: title, tint: AndemosColors.accent) {
            StudyBulletList(items: items, tint: AndemosColors.accent)
        }
    }
}

#Preview {
    NavigationStack { FaithStagesView() }
}
