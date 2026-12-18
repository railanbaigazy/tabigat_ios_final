import Foundation

extension Notification.Name {
    static let spottedSpeciesDidChange = Notification.Name(
        "spottedSpeciesDidChange"
    )
}

@MainActor
final class SpottedStore {

    static let shared = SpottedStore()

    private(set) var items: [SpottedSpecies] = []
    private let fileURL: URL

    init(fileName: String = "spotted.json") {
        let folder =
            FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask
            ).first
            ?? FileManager.default.temporaryDirectory
        fileURL = folder.appendingPathComponent(fileName)
        load()
    }
    
    // MARK: - Reading

    func contains(_ speciesID: Int) -> Bool {
        items.contains { $0.species.id == speciesID }
    }

    func note(for speciesID: Int) -> String {
        items.first { $0.species.id == speciesID }?.note ?? ""
    }
    
    // MARK: - Changing
    
    func setSpotted(_ isSpotted: Bool, species: SpeciesSummary) {
        if isSpotted {
            guard !contains(species.id) else { return }
            items.insert(
                SpottedSpecies(species: species, note: "", spottedAt: Date()),
                at: 0
            )
        } else {
            items.removeAll { $0.species.id == species.id }
        }
        save()
    }

    func setNote(_ note: String, for speciesID: Int) {
        guard
            let index = items.firstIndex(where: { $0.species.id == speciesID })
        else { return }
        items[index].note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        save()
    }

    func remove(at index: Int) {
        guard items.indices.contains(index) else { return }
        items.remove(at: index)
        save()
    }

    // MARK: - Disk
    
    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        items =
            (try? JSONDecoder().decode([SpottedSpecies].self, from: data)) ?? []
    }

    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            try? data.write(to: fileURL, options: .atomic)
        }
        NotificationCenter.default.post(
            name: .spottedSpeciesDidChange,
            object: self
        )
    }
}
