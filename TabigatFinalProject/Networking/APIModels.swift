import Foundation

// MARK: - Responses
/// GET /observations/species_counts
struct SpeciesCountsResponse: Decodable {
    let totalResults: Int
    let page: Int
    let perPage: Int
    let results: [SpeciesCountDTO]

    enum CodingKeys: String, CodingKey {
        case totalResults = "total_results"
        case page
        case perPage = "per_page"
        case results
    }
}

/// GET /taxa/{id}
struct TaxonResponse: Decodable {
    let results: [TaxonDTO]
}

// MARK: - Parts
struct SpeciesCountDTO: Decodable {
    let count: Int
    let taxon: TaxonDTO
}

struct TaxonDTO: Decodable {
    let id: Int
    let name: String
    let rank: String?
    let preferredCommonName: String?
    let iconicTaxonName: String?
    let defaultPhoto: PhotoDTO?
    let wikipediaSummary: String?
    let ancestors: [AncestorDTO]?

    enum CodingKeys: String, CodingKey {
        case id, name, rank, ancestors
        case preferredCommonName = "preferred_common_name"
        case iconicTaxonName = "iconic_taxon_name"
        case defaultPhoto = "default_photo"
        case wikipediaSummary = "wikipedia_summary"
    }
}

struct PhotoDTO: Decodable {
    let mediumURL: String?
    let attribution: String?

    enum CodingKeys: String, CodingKey {
        case mediumURL = "medium_url"
        case attribution
    }
}

struct AncestorDTO: Decodable {
    let rank: String?
    let name: String
}

// MARK: - Mapping to app models
extension SpeciesSummary {
    init(_ dto: SpeciesCountDTO) {
        let taxon = dto.taxon
        self.init(
            id: taxon.id,
            commonName: taxon.preferredCommonName ?? taxon.name,
            scientificName: taxon.name,
            rank: taxon.rank ?? "",
            group: SpeciesGroup(iconicTaxonName: taxon.iconicTaxonName),
            photoURL: taxon.defaultPhoto?.mediumURL.flatMap { URL(string: $0) },
            photoAttribution: taxon.defaultPhoto?.attribution,
            observationCount: dto.count
        )
    }
}

extension SpeciesDetail {
    init(_ taxon: TaxonDTO) {
        let text = taxon.wikipediaSummary?.strippingHTML ?? ""
        summary = text.isEmpty ? nil : text
        family = taxon.ancestors?.first { $0.rank == "family" }?.name
    }
}
