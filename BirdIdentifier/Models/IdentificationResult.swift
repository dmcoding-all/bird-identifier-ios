import Foundation
import SwiftData

@Model
final class IdentificationResult {
    var id: UUID
    var date: Date
    var imageData: Data?
    var commonName: String
    var scientificName: String
    var family: String
    var habitat: String
    var birdDescription: String
    var funFacts: [String]
    var conservationStatus: String
    var confidence: Double
    var latitude: Double?
    var longitude: Double?
    var locationName: String?
    var notes: String

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        imageData: Data? = nil,
        commonName: String,
        scientificName: String,
        family: String,
        habitat: String,
        birdDescription: String,
        funFacts: [String] = [],
        conservationStatus: String = "Least Concern",
        confidence: Double = 0.0,
        latitude: Double? = nil,
        longitude: Double? = nil,
        locationName: String? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.date = date
        self.imageData = imageData
        self.commonName = commonName
        self.scientificName = scientificName
        self.family = family
        self.habitat = habitat
        self.birdDescription = birdDescription
        self.funFacts = funFacts
        self.conservationStatus = conservationStatus
        self.confidence = confidence
        self.latitude = latitude
        self.longitude = longitude
        self.locationName = locationName
        self.notes = notes
    }

    var bird: Bird {
        Bird(
            commonName: commonName,
            scientificName: scientificName,
            family: family,
            habitat: habitat,
            description: birdDescription,
            funFacts: funFacts,
            conservationStatus: Bird.ConservationStatus(rawValue: conservationStatus) ?? .leastConcern
        )
    }
}
