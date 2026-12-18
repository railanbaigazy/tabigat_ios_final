import Foundation

enum AppConfig {
    static let regionName = "Almaty"
    static let latitude = 43.2389
    static let longitude = 76.8897
    static let radiusKilometers = 50
    static let pageSize = 50
    static let apiBaseURL = "https://api.inaturalist.org/v1"

    static func makeSpeciesService() -> any SpeciesService {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-mockError") {
            return MockSpeciesService(failure: .offline)
        }
        if arguments.contains("-mockData") {
            return MockSpeciesService()
        }
        return INaturalistService()
    }
}

enum SegueID {
    static let showDetail = "showDetail"
    static let showFilter = "showFilter"
}
