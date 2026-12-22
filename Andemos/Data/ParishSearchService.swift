//
//  ParishSearchService.swift
//  Andemos
//
//  Worldwide parish search against live Apple Maps results, confirmed against
//  each listing's own website.
//
//  Apple Maps is searched twice over: with Catholic phrases in the place's own
//  languages, and with plain "church" so that Catholic churches whose listings
//  never say "Catholic" are found too. Every listing the name and web address
//  cannot settle has its website opened and read for a diocese, "Catholic
//  church", or Mass times beside confession.
//
//  The rules — which words to search in which language, which listings to drop,
//  what counts as evidence, how a listing gets a stable identity — live in
//  `ParishDirectory.swift`, free of MapKit and networking, so they can be tested.
//

import CoreLocation
import Foundation
import MapKit

nonisolated enum ParishSearchError: Error, Equatable {
    case emptyPlace
    case placeNotFound
    case searchFailed
    /// A newer search replaced this one.
    case cancelled
}

/// What the reader asked to search: a typed place, or a country or continent
/// chosen from the menus.
nonisolated enum ParishSearchTarget: Sendable, Equatable {
    case place(String, ParishSearchScope)
    case country(ParishCountry)
    case continent(ParishContinent)
}

@MainActor
enum ParishSearchService {

    /// One spot Apple Maps is searched around.
    private struct SearchPoint {
        let location: CLLocation
        /// Half the width of the square searched, in meters.
        let radiusMeters: Double
    }

    /// How many points a state, region, or country is spread over, per side.
    private static let gridSide = 3

    /// Finds the place, then searches for Catholic churches across it in the
    /// place's own languages.
    static func search(_ target: ParishSearchTarget) async throws(ParishSearchError) -> [ParishSearchResult] {
        // 1. Turn the target into the points to search around.
        let (points, countryCode, spreads) = try await searchPoints(for: target)

        // A large place gets fewer phrases per point, so the many points stay
        // within Apple Maps' request limits and the search stays quick.
        let catholicTerms = ParishQueryTerms.terms(forCountryCode: countryCode)
        let searches: [(String, Bool)] = switch target {
        case .continent:
            [("Catholic cathedral", true), ("basilica", true)]
        case .place(_, let scope) where !scope.spreadsAcrossPlace:
            catholicTerms.map { ($0, true) } + ParishQueryTerms.general.map { ($0, false) }
        default:
            ([catholicTerms.first, ParishQueryTerms.local[countryCode?.uppercased() ?? ""]?.first]
                .compactMap { $0 }).map { ($0, true) }
        }

        // 2. Search each phrase at each point, merging by stable identity and
        //    remembering whether any Catholic search returned the listing.
        var found: [UUID: (item: MKMapItem, catholicSearch: Bool)] = [:]
        var anySucceeded = false

        for point in points {
            let region = MKCoordinateRegion(
                center: point.location.coordinate,
                latitudinalMeters: point.radiusMeters * 2,
                longitudinalMeters: point.radiusMeters * 2
            )
            for (term, isCatholicSearch) in searches {
                guard !Task.isCancelled else { throw .cancelled }
                let searchRequest = MKLocalSearch.Request()
                searchRequest.naturalLanguageQuery = term
                searchRequest.region = region
                searchRequest.resultTypes = .pointOfInterest

                guard let response = try? await MKLocalSearch(request: searchRequest).start() else { continue }
                anySucceeded = true

                for item in response.mapItems {
                    guard let id = identity(of: item),
                          item.location.distance(from: point.location) <= point.radiusMeters * 1.5
                    else { continue }
                    let earlier = found[id]?.catholicSearch ?? false
                    found[id] = (item, earlier || isCatholicSearch)
                }
            }
        }

        guard !Task.isCancelled else { throw .cancelled }
        guard anySucceeded else { throw .searchFailed }
        // Distance is measured from the place for a small search; across a
        // whole state or continent it would only be distance from its middle.
        let anchor = spreads ? nil : points.first?.location

        // 3. Classify by name and web address, then read the websites of the
        //    listings those cannot settle.
        var results: [ParishSearchResult] = []
        var toCheck: [(index: Int, url: URL)] = []
        for (item, catholicSearch) in found.values {
            guard let name = item.name, !name.isEmpty else { continue }
            let classification = CatholicListingFilter.classify(
                name: name, website: item.url, foundByCatholicSearch: catholicSearch
            )
            guard classification.likelihood != .excluded,
                  let result = result(from: item, near: anchor, classification: classification)
            else { continue }
            if classification.likelihood == .unconfirmed, let url = item.url {
                toCheck.append((results.count, url))
            }
            results.append(result)
        }

        guard !Task.isCancelled else { throw .cancelled }
        for (index, page) in await ParishWebsiteReader.read(toCheck.map(\.url)).enumerated() {
            guard let page, let verdict = CatholicListingFilter.classify(pageText: page) else { continue }
            let target = toCheck[index].index
            results[target] = results[target].reclassified(verdict)
        }

        // A plain "church" result that nothing confirmed is most likely another
        // church; only Catholic searches keep an unconfirmed listing.
        let catholicSearchIDs = Set(found.filter { $0.value.catholicSearch }.keys)
        results.removeAll { result in
            result.likelihood == .excluded
                || (result.likelihood == .unconfirmed && !catholicSearchIDs.contains(result.id))
        }

        guard !Task.isCancelled else { throw .cancelled }

        // Confirmed Catholic churches first, then by distance — or, across a
        // large place, by city so each city's churches sit together.
        return results.sorted { lhs, rhs in
            if lhs.likelihood != rhs.likelihood { return lhs.likelihood == .catholic }
            if spreads {
                let order = lhs.reference.city.localizedStandardCompare(rhs.reference.city)
                if order != .orderedSame { return order == .orderedAscending }
                return lhs.reference.name.localizedStandardCompare(rhs.reference.name) == .orderedAscending
            }
            return (lhs.distanceMeters ?? .infinity) < (rhs.distanceMeters ?? .infinity)
        }
    }

    // MARK: - Where to search

    private static func searchPoints(
        for target: ParishSearchTarget
    ) async throws(ParishSearchError) -> (points: [SearchPoint], countryCode: String?, spreads: Bool) {
        switch target {
        case .place(let place, let scope):
            let trimmed = place.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { throw .emptyPlace }
            if scope.spreadsAcrossPlace {
                let (extent, code) = try await extent(of: trimmed, fallbackRadius: scope.radiusMeters)
                return (grid(over: extent), code, true)
            }
            let anchor = try await geocode(trimmed)
            return ([SearchPoint(location: anchor.location, radiusMeters: scope.radiusMeters)],
                    anchor.addressRepresentations?.region?.identifier, false)

        case .country(let country):
            let (extent, _) = try await extent(of: country.name, fallbackRadius: ParishSearchScope.country.radiusMeters)
            return (grid(over: extent), country.code, true)

        case .continent(let continent):
            // The continent's great Catholic cities, each searched for its
            // cathedrals and basilicas.
            var points: [SearchPoint] = []
            for city in continent.anchorCities {
                guard !Task.isCancelled else { throw .cancelled }
                if let anchor = try? await geocode(city) {
                    points.append(SearchPoint(location: anchor.location, radiusMeters: 30_000))
                }
            }
            guard !points.isEmpty else { throw .placeNotFound }
            return (points, nil, true)
        }
    }

    private static func geocode(_ place: String) async throws(ParishSearchError) -> MKMapItem {
        guard let request = MKGeocodingRequest(addressString: place) else { throw .emptyPlace }
        do {
            guard let item = try await request.mapItems.first else { throw ParishSearchError.placeNotFound }
            return item
        } catch {
            throw .placeNotFound
        }
    }

    /// The map rectangle a state, region, or country covers, from Apple
    /// Maps' own outline of the place, and its country.
    private static func extent(
        of place: String,
        fallbackRadius: Double
    ) async throws(ParishSearchError) -> (MKCoordinateRegion, String?) {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = place
        request.resultTypes = .address
        if let response = try? await MKLocalSearch(request: request).start(),
           let first = response.mapItems.first {
            return (response.boundingRegion, first.addressRepresentations?.region?.identifier)
        }
        // No outline: a generous square around the place's center.
        let anchor = try await geocode(place)
        let region = MKCoordinateRegion(
            center: anchor.location.coordinate,
            latitudinalMeters: fallbackRadius * 2,
            longitudinalMeters: fallbackRadius * 2
        )
        return (region, anchor.addressRepresentations?.region?.identifier)
    }

    /// Search points spread evenly across a rectangle, so its far corners are
    /// searched as well as its middle.
    private static func grid(over region: MKCoordinateRegion) -> [SearchPoint] {
        let side = gridSide
        let latStep = region.span.latitudeDelta / Double(side)
        let lonStep = region.span.longitudeDelta / Double(side)
        let origin = (
            latitude: region.center.latitude - region.span.latitudeDelta / 2 + latStep / 2,
            longitude: region.center.longitude - region.span.longitudeDelta / 2 + lonStep / 2
        )
        // Half a cell, in meters, measured on the wider of the two sides.
        let cellMeters = max(
            latStep * 111_000,
            lonStep * 111_000 * cos(region.center.latitude * .pi / 180)
        )
        let radius = max(cellMeters / 2, 15_000)

        return (0..<side).flatMap { row in
            (0..<side).map { column in
                SearchPoint(
                    location: CLLocation(
                        latitude: origin.latitude + Double(row) * latStep,
                        longitude: origin.longitude + Double(column) * lonStep
                    ),
                    radiusMeters: radius
                )
            }
        }
    }

    private static func identity(of item: MKMapItem) -> UUID? {
        guard let name = item.name, !name.isEmpty else { return nil }
        let coordinate = item.location.coordinate
        return ParishIdentity.uuid(
            mapsIdentifier: item.identifier?.rawValue,
            name: name,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
    }

    /// Translates one map item into a parish reference labelled with its source.
    private static func result(
        from item: MKMapItem,
        near origin: CLLocation?,
        classification: CatholicListingFilter.Classification
    ) -> ParishSearchResult? {
        guard let name = item.name, !name.isEmpty else { return nil }
        let coordinate = item.location.coordinate
        let representations = item.addressRepresentations

        let reference = ParishReference(
            id: ParishIdentity.uuid(
                mapsIdentifier: item.identifier?.rawValue,
                name: name,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            ),
            name: name,
            dioceseName: nil,
            city: representations?.cityName ?? "",
            region: "",
            verification: .unverified,
            updatedAt: Date(),
            source: .appleMaps,
            country: representations?.regionName,
            address: item.address?.fullAddress,
            phoneNumber: item.phoneNumber,
            website: item.url,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            timeZoneIdentifier: item.timeZone?.identifier
        )

        return ParishSearchResult(
            reference: reference,
            likelihood: classification.likelihood,
            evidence: classification.evidence,
            distanceMeters: origin.map { item.location.distance(from: $0) }
        )
    }
}

/// Opens parish websites and returns their visible text, for
/// `CatholicListingFilter.classify(pageText:)`.
///
/// Bounded so a search never stalls on the web: a few pages at a time, a short
/// timeout each, and only the first part of each page — the name, the diocese,
/// and the Mass times are near the top. No cookies or cache are kept.
nonisolated enum ParishWebsiteReader {
    static let timeout: TimeInterval = 6
    static let maximumBytes = 300_000
    static let concurrentPages = 6
    /// Searches in a dense city can return dozens of listings; beyond this many
    /// unsettled ones, the rest stay unconfirmed rather than slow the search.
    static let maximumPages = 30

    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout * 2
        configuration.httpAdditionalHeaders = ["Accept": "text/html"]
        return URLSession(configuration: configuration)
    }()

    /// The text of each page, in order, or nil where it could not be read.
    static func read(_ urls: [URL]) async -> [String?] {
        var pages = [String?](repeating: nil, count: urls.count)
        let work = Array(urls.prefix(maximumPages).enumerated())
        await withTaskGroup(of: (Int, String?).self) { group in
            var next = 0
            func enqueue() {
                guard next < work.count else { return }
                let (index, url) = work[next]
                next += 1
                group.addTask { (index, await text(of: url)) }
            }
            for _ in 0..<concurrentPages { enqueue() }
            for await (index, text) in group {
                pages[index] = text
                enqueue()
            }
        }
        return pages
    }

    private static func text(of url: URL) async -> String? {
        // App Transport Security allows only HTTPS.
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        if components?.scheme?.lowercased() == "http" { components?.scheme = "https" }
        guard let secure = components?.url else { return nil }

        do {
            let (bytes, response) = try await session.bytes(from: secure)
            guard let http = response as? HTTPURLResponse, (200..<400).contains(http.statusCode) else { return nil }
            var data = Data()
            data.reserveCapacity(64_000)
            for try await byte in bytes {
                data.append(byte)
                if data.count >= maximumBytes { break }
            }
            let html = String(decoding: data, as: UTF8.self)
            return visibleText(of: html)
        } catch {
            return nil
        }
    }

    /// Drops scripts, styles, and tags, keeping the words a reader would see
    /// plus the page title and description.
    static func visibleText(of html: String) -> String {
        html.replacingOccurrences(of: "<script[\\s\\S]*?</script>", with: " ", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: "<style[\\s\\S]*?</style>", with: " ", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: "<[^>]+content=\"([^\"]*)\"[^>]*>", with: " $1 ", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
    }
}
