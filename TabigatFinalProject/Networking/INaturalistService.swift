import Foundation

// Docs: https://api.inaturalist.org/v1/docs/
struct INaturalistService: SpeciesService {
    
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchSpecies(matching searchText: String, filter: FilterOptions) async throws -> [SpeciesSummary] {
        var query = [
            URLQueryItem(name: "lat", value: String(AppConfig.latitude)),
            URLQueryItem(name: "lng", value: String(AppConfig.longitude)),
            URLQueryItem(name: "radius", value: String(AppConfig.radiusKilometers)),
            URLQueryItem(name: "verifiable", value: "true"),
            URLQueryItem(name: "locale", value: "en"),
            URLQueryItem(name: "per_page", value: String(AppConfig.pageSize))
        ]
        if filter.onlyWithPhotos {
            query.append(URLQueryItem(name: "photos", value: "true"))
        }
        if let group = filter.group {
            query.append(URLQueryItem(name: "iconic_taxa", value: group.rawValue))
        }
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty {
            query.append(URLQueryItem(name: "q", value: text))
            query.append(URLQueryItem(name: "search_on", value: "names"))
        }

        let response: SpeciesCountsResponse = try await get("/observations/species_counts", query: query)
        return response.results.map { SpeciesSummary($0) }
    }

    func fetchDetail(for speciesID: Int) async throws -> SpeciesDetail {
        let query = [URLQueryItem(name: "locale", value: "en")]
        let response: TaxonResponse = try await get("/taxa/\(speciesID)", query: query)
        guard let taxon = response.results.first else { throw NetworkError.notFound }
        return SpeciesDetail(taxon)
    }

    private func get<Response: Decodable>(_ path: String, query: [URLQueryItem]) async throws -> Response {
        guard var components = URLComponents(string: AppConfig.apiBaseURL + path) else {
            throw NetworkError.invalidURL
        }
        components.queryItems = query
        guard let url = components.url else { throw NetworkError.invalidURL }

        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else { throw NetworkError.unknown }
        guard (200..<300).contains(http.statusCode) else { throw NetworkError.badStatus(http.statusCode) }

        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw NetworkError.decoding
        }
    }
}
