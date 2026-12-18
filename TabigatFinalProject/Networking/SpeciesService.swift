import Foundation

protocol SpeciesService: Sendable {
    func fetchSpecies(matching searchText: String, filter: FilterOptions)
        async throws -> [SpeciesSummary]
    func fetchDetail(for speciesID: Int) async throws -> SpeciesDetail
}

enum NetworkError: LocalizedError {
    case invalidURL
    case offline
    case badStatus(Int)
    case decoding
    case notFound
    case unknown

    init(_ error: Error) {
        if let networkError = error as? NetworkError {
            self = networkError
        } else if let urlError = error as? URLError,
            [.notConnectedToInternet, .networkConnectionLost, .timedOut]
                .contains(urlError.code)
        {
            self = .offline
        } else if error is DecodingError {
            self = .decoding
        } else {
            self = .unknown
        }
    }

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request couldn’t be built."
        case .offline:
            return "Check your internet connection and try again."
        case .badStatus(429):
            return "iNaturalist is busy. Wait a minute and try again."
        case .badStatus(let code):
            return
                "iNaturalist answered with error \(code). Try again in a moment."
        case .decoding:
            return "iNaturalist sent data the app couldn’t read."
        case .notFound:
            return "This species is no longer on iNaturalist."
        case .unknown:
            return "Something went wrong. Try again."
        }
    }
}
