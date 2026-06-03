import Foundation
import UIKit

struct BirdIdentificationResponse {
    let bird: Bird
    let confidence: Double
}

@Observable
final class BirdIdentifierService {
    var isIdentifying = false
    var errorMessage: String?

    private var apiKey: String { UserDefaults.standard.string(forKey: "anthropicAPIKey") ?? "" }
    private let apiURL = "https://api.anthropic.com/v1/messages"

    func identifyBird(from image: UIImage) async throws -> BirdIdentificationResponse {
        guard !apiKey.isEmpty else { throw BirdIdentifierError.missingAPIKey }
        guard let imageData = image.jpegData(compressionQuality: 0.8) else { throw BirdIdentifierError.invalidImage }

        let base64Image = imageData.base64EncodedString()
        let prompt = """
        You are an expert ornithologist. Analyze this image and identify the bird.
        Respond with ONLY a valid JSON object in this exact format, no markdown:
        {
            "commonName": "American Robin",
            "scientificName": "Turdus migratorius",
            "family": "Turdidae",
            "habitat": "Forests, gardens, parks",
            "description": "A medium-sized songbird with a distinctive orange-red breast.",
            "funFacts": ["Males arrive in spring before females.", "They use mud to build their nests."],
            "conservationStatus": "Least Concern",
            "confidence": 0.95
        }
        Conservation status must be one of: "Least Concern", "Near Threatened", "Vulnerable", "Endangered", "Critically Endangered"
        Confidence is a number between 0 and 1. If no bird is visible, use "Unknown Bird" for commonName.
        """

        let requestBody: [String: Any] = [
            "model": "claude-opus-4-8",
            "max_tokens": 1024,
            "messages": [[
                "role": "user",
                "content": [
                    ["type": "image", "source": [
                        "type": "base64",
                        "media_type": "image/jpeg",
                        "data": base64Image
                    ]],
                    ["type": "text", "text": prompt]
                ]
            ]]
        ]

        var request = URLRequest(url: URL(string: apiURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw BirdIdentifierError.apiError
        }

        let apiResponse = try JSONDecoder().decode(AnthropicResponse.self, from: data)
        guard let content = apiResponse.content.first?.text else { throw BirdIdentifierError.parsingError }

        let jsonString = extractJSON(from: content)
        guard let jsonData = jsonString.data(using: .utf8) else { throw BirdIdentifierError.parsingError }

        let birdData = try JSONDecoder().decode(BirdAPIResponse.self, from: jsonData)

        let bird = Bird(
            commonName: birdData.commonName,
            scientificName: birdData.scientificName,
            family: birdData.family,
            habitat: birdData.habitat,
            description: birdData.description,
            funFacts: birdData.funFacts,
            conservationStatus: Bird.ConservationStatus(rawValue: birdData.conservationStatus) ?? .leastConcern
        )

        return BirdIdentificationResponse(bird: bird, confidence: birdData.confidence)
    }

    private func extractJSON(from text: String) -> String {
        if let start = text.range(of: "{"),
           let end = text.range(of: "}", options: .backwards) {
            return String(text[start.lowerBound...end.upperBound])
        }
        return text
    }
}

enum BirdIdentifierError: LocalizedError {
    case missingAPIKey
    case invalidImage
    case apiError
    case parsingError

    var errorDescription: String? {
        switch self {
        case .missingAPIKey: return "Please add your Anthropic API key in Settings"
        case .invalidImage:  return "Could not process the selected image"
        case .apiError:      return "API request failed. Check your connection and API key"
        case .parsingError:  return "Could not parse the bird identification response"
        }
    }
}

// MARK: - Private response types

private struct AnthropicResponse: Codable {
    let content: [ContentBlock]
    struct ContentBlock: Codable {
        let type: String
        let text: String?
    }
}

private struct BirdAPIResponse: Codable {
    let commonName: String
    let scientificName: String
    let family: String
    let habitat: String
    let description: String
    let funFacts: [String]
    let conservationStatus: String
    let confidence: Double
}
