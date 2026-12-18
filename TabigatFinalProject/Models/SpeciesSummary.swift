import Foundation

struct SpeciesSummary: Codable, Hashable {

    let id: Int
    let commonName: String
    let scientificName: String
    let rank: String
    let group: SpeciesGroup
    let photoURL: URL?
    let photoAttribution: String?
    let observationCount: Int

    var largePhotoURL: URL? {
        guard let photoURL else { return nil }

        return URL(
            string: photoURL.absoluteString.replacingOccurrences(
                of: "/medium.",
                with: "/large."
            )
        )
    }

    var iNaturalistURL: URL? {
        URL(string: "https://www.inaturalist.org/taxa/\(id)")
    }
}

struct SpeciesDetail {
    let summary: String?
    let family: String?
}

struct SpottedSpecies: Codable {
    let species: SpeciesSummary
    var note: String
    let spottedAt: Date
}
