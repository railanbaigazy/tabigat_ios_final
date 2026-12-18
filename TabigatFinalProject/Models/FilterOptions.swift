import Foundation

struct FilterOptions: Equatable {

    var group: SpeciesGroup?
    var sortOrder: SortOrder = .mostObserved
    var onlyWithPhotos = true
    var hideSpotted = false

    static let standard = FilterOptions()

    var summary: String {
        let groupTitle = group?.title ?? "All groups"
        return "\(groupTitle) · \(sortOrder.title)"
    }

    func needsReload(comparedTo other: FilterOptions) -> Bool {
        group != other.group || onlyWithPhotos != other.onlyWithPhotos
    }

    func apply(
        to species: [SpeciesSummary],
        isSpotted: (SpeciesSummary) -> Bool
    ) -> [SpeciesSummary] {
        var result = hideSpotted ? species.filter { !isSpotted($0) } : species
        if sortOrder == .nameAscending {
            result.sort {
                $0.commonName.localizedCaseInsensitiveCompare($1.commonName)
                    == .orderedAscending
            }
        }
        return result
    }
}
