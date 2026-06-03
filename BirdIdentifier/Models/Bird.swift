import Foundation
import SwiftUI

struct Bird: Identifiable, Codable, Hashable {
    let id: UUID
    var commonName: String
    var scientificName: String
    var family: String
    var habitat: String
    var description: String
    var funFacts: [String]
    var conservationStatus: ConservationStatus
    var imageURL: String?

    enum ConservationStatus: String, Codable, CaseIterable {
        case leastConcern       = "Least Concern"
        case nearThreatened     = "Near Threatened"
        case vulnerable         = "Vulnerable"
        case endangered         = "Endangered"
        case criticallyEndangered = "Critically Endangered"

        var color: Color {
            switch self {
            case .leastConcern:         return .green
            case .nearThreatened:       return .yellow
            case .vulnerable:           return .orange
            case .endangered:           return .red
            case .criticallyEndangered: return .purple
            }
        }

        var icon: String {
            switch self {
            case .leastConcern:         return "checkmark.circle.fill"
            case .nearThreatened:       return "exclamationmark.circle.fill"
            case .vulnerable:           return "exclamationmark.triangle.fill"
            case .endangered:           return "xmark.circle.fill"
            case .criticallyEndangered: return "exclamationmark.octagon.fill"
            }
        }
    }

    init(
        id: UUID = UUID(),
        commonName: String,
        scientificName: String,
        family: String,
        habitat: String,
        description: String,
        funFacts: [String] = [],
        conservationStatus: ConservationStatus = .leastConcern,
        imageURL: String? = nil
    ) {
        self.id = id
        self.commonName = commonName
        self.scientificName = scientificName
        self.family = family
        self.habitat = habitat
        self.description = description
        self.funFacts = funFacts
        self.conservationStatus = conservationStatus
        self.imageURL = imageURL
    }
}
