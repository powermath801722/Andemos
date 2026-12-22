//
//  TestStore.swift
//  AndemosTests
//
//  Isolated SwiftData stores for tests.
//

import Foundation
import SwiftData
import Testing
@testable import Andemos

@MainActor
enum TestStore {

    /// A fresh, isolated in-memory container.
    ///
    /// The configuration is given a unique name. Without one, every in-memory
    /// configuration is named "default", so tests running in parallel build
    /// several containers over the same store identity in a single process and
    /// SwiftData traps during a fetch.
    static func makeContainer() throws -> ModelContainer {
        let schema = Schema(AndemosSchema.models)
        let configuration = ModelConfiguration(
            "andemos-tests-\(UUID().uuidString)",
            schema: schema,
            isStoredInMemoryOnly: true
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    /// A calendar pinned to a fixed zone, so day-key behavior does not depend on
    /// where the machine running the tests happens to be.
    static func calendar(
        timeZone identifier: String = "America/New_York"
    ) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: identifier)!
        return calendar
    }
}
