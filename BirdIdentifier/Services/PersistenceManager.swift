import Foundation
import SwiftData
import UIKit

final class PersistenceManager {
    static let shared = PersistenceManager()

    private init() {}

    func saveResult(
        _ bird: Bird,
        image: UIImage?,
        confidence: Double,
        context: ModelContext
    ) {
        let imageData = image?.jpegData(compressionQuality: 0.7)
        let result = IdentificationResult(
            imageData: imageData,
            commonName: bird.commonName,
            scientificName: bird.scientificName,
            family: bird.family,
            habitat: bird.habitat,
            birdDescription: bird.description,
            funFacts: bird.funFacts,
            conservationStatus: bird.conservationStatus.rawValue,
            confidence: confidence
        )
        context.insert(result)
        try? context.save()
    }

    func deleteResult(_ result: IdentificationResult, context: ModelContext) {
        context.delete(result)
        try? context.save()
    }

    func deleteAllResults(context: ModelContext) throws {
        try context.delete(model: IdentificationResult.self)
        try context.save()
    }
}
