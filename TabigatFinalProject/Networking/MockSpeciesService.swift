import Foundation

struct MockSpeciesService: SpeciesService {
    private let failure: NetworkError?

    init(failure: NetworkError? = nil) {
        self.failure = failure
    }

    func fetchSpecies(matching searchText: String, filter: FilterOptions)
        async throws -> [SpeciesSummary]
    {
        try await Task.sleep(nanoseconds: 800_000_000)
        if let failure { throw failure }
        let text = searchText.lowercased()
        return Self.samples.filter { species in
            let groupMatches =
                filter.group == nil || species.group == filter.group
            let textMatches =
                text.isEmpty
                || species.commonName.lowercased().contains(text)
                || species.scientificName.lowercased().contains(text)
            return groupMatches && textMatches
        }
    }

    func fetchDetail(for speciesID: Int) async throws -> SpeciesDetail {
        try await Task.sleep(nanoseconds: 500_000_000)
        if let failure { throw failure }
        return SpeciesDetail(
            summary:
                "Offline sample text. Run the app without -mockData to load the real description from iNaturalist.",
            family: nil
        )
    }

    private static let samples: [SpeciesSummary] = [
        sample(1, "Eurasian Magpie", "Pica pica", .birds, 2318),
        sample(2, "Common Myna", "Acridotheres tristis", .birds, 1906),
        sample(3, "Tian Shan Spruce", "Picea schrenkiana", .plants, 637),
        sample(4, "Sievers' Apple", "Malus sieversii", .plants, 412),
        sample(5, "Common Kestrel", "Falco tinnunculus", .birds, 351),
        sample(6, "Old World Swallowtail", "Papilio machaon", .insects, 289),
        sample(7, "Red Squirrel", "Sciurus vulgaris", .mammals, 174),
    ]

    private static func sample(
        _ id: Int,
        _ name: String,
        _ latin: String,
        _ group: SpeciesGroup,
        _ count: Int
    ) -> SpeciesSummary {
        SpeciesSummary(
            id: id,
            commonName: name,
            scientificName: latin,
            rank: "species",
            group: group,
            photoURL: nil,
            photoAttribution: nil,
            observationCount: count
        )
    }
}
