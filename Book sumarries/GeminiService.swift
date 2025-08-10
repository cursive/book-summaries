//
//  GeminiService.swift
//  Book sumarries
//
//  Created by Verk on 8/9/25.
//

import Foundation

@MainActor
class GeminiService: ObservableObject {
    
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent"
    
    func generateSummary(prompt: String, apiKey: String) async throws -> String {
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            throw GeminiError.invalidURL
        }
        
        let requestBody = GeminiRequest(
            contents: [
                GeminiContent(
                    parts: [
                        GeminiPart(text: prompt)
                    ]
                )
            ],
            generationConfig: GeminiGenerationConfig(
                temperature: 0.7,
                topK: 40,
                topP: 0.95,
                maxOutputTokens: 1024
            )
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            throw GeminiError.encodingError(error)
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw GeminiError.invalidResponse
            }
            
            if httpResponse.statusCode == 401 {
                throw GeminiError.invalidAPIKey
            } else if httpResponse.statusCode == 429 {
                throw GeminiError.rateLimitExceeded
            } else if httpResponse.statusCode != 200 {
                throw GeminiError.httpError(httpResponse.statusCode)
            }
            
            let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
            
            guard let candidate = geminiResponse.candidates.first,
                  let part = candidate.content.parts.first else {
                throw GeminiError.noContent
            }
            
            return part.text
            
        } catch is DecodingError {
            throw GeminiError.decodingError
        } catch {
            throw GeminiError.networkError(error)
        }
    }
}

// MARK: - Gemini API Models

struct GeminiRequest: Codable {
    let contents: [GeminiContent]
    let generationConfig: GeminiGenerationConfig
}

struct GeminiContent: Codable {
    let parts: [GeminiPart]
}

struct GeminiPart: Codable {
    let text: String
}

struct GeminiGenerationConfig: Codable {
    let temperature: Double
    let topK: Int
    let topP: Double
    let maxOutputTokens: Int
}

struct GeminiResponse: Codable {
    let candidates: [GeminiCandidate]
}

struct GeminiCandidate: Codable {
    let content: GeminiContent
    let finishReason: String?
    let index: Int?
}

// MARK: - Error Types

enum GeminiError: Error, LocalizedError {
    case invalidURL
    case invalidAPIKey
    case rateLimitExceeded
    case httpError(Int)
    case encodingError(Error)
    case decodingError
    case networkError(Error)
    case noContent
    case invalidResponse
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .invalidAPIKey:
            return "Invalid API key. Please check your Gemini API key in Settings."
        case .rateLimitExceeded:
            return "API rate limit exceeded. Please try again later."
        case .httpError(let code):
            return "HTTP error \(code). Please try again."
        case .encodingError:
            return "Failed to encode request"
        case .decodingError:
            return "Failed to decode API response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .noContent:
            return "No content received from API"
        case .invalidResponse:
            return "Invalid response from API"
        }
    }
} 