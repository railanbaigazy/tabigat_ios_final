import Foundation

enum SpeciesGroup: String, Codable, CaseIterable {

    case birds = "Aves"
    case plants = "Plantae"
    case insects = "Insecta"
    case mammals = "Mammalia"
    case other = "Other"

    static let filterable: [SpeciesGroup] = [
        .birds, .plants, .insects, .mammals,
    ]

    init(iconicTaxonName: String?) {
        self = SpeciesGroup(rawValue: iconicTaxonName ?? "") ?? .other
    }

    var title: String {
        switch self {
        case .birds: return "Birds"
        case .plants: return "Plants"
        case .insects: return "Insects"
        case .mammals: return "Mammals"
        case .other: return "Other"
        }
    }
}

enum SortOrder: Int, CaseIterable {
    case mostObserved = 0
    case nameAscending = 1

    var title: String {
        switch self {
        case .mostObserved: return "Most observed"
        case .nameAscending: return "Name A–Z"
        }
    }
}
