//
//  ClaudeService.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//
import Foundation

struct ClaudeMessage: Codable {
    let role: String
    let content: String
}

struct ClaudeRequest: Codable {
    let model: String
    let maxTokens: Int
    let system: String
    let messages: [ClaudeMessage]
    
    enum CodingKeys: String, CodingKey {
        case model
        case maxTokens = "max_tokens"
        case system
        case messages
    }
}

struct ClaudeResponse: Codable {
    let content: [ContentBlock]
}

struct ContentBlock: Codable {
    let type: String
    let text: String
}

private struct CardResponse: Codable {
    let question: String
    let answer: String
}

private struct EvaluationResponse: Codable {
    let score: Int
    let feedback: String
}

final class ClaudeService: AIServiceProtocol {
    static let shared = ClaudeService()
    
    private init() {}
    
    private let apiKey: String = ""
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private var headers: [String: String] {
        [
            "x-api-key": apiKey,
            "anthropic-version": "2023-06-01"
        ]
    }
    
    private func sendMessage(system: String, userMessage: String) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw SwiftMindError.invalidURL
        }
        let request = ClaudeRequest(
            model: "claude-haiku-4-5-20251001",
            maxTokens: 1000,
            system: system,
            messages: [ClaudeMessage(role: "user", content: userMessage)]
        )
      
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.allHTTPHeaderFields = headers
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse,
              http.statusCode == 200 else {
            throw SwiftMindError.invalidResponse
        }
        let claudeResponse = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        guard let firstBlock = claudeResponse.content.first else {
            throw SwiftMindError.invalidResponse
        }
        return firstBlock.text
    }
    
    func generateQuestion(for theme: String) async throws -> Card {
        let text = try await sendMessage(
            system: """
                       Ты преподаватель Swift. Генерируй вопросы для карточек повторения.
                       Отвечай в формате JSON: {"question": "...", "answer": "..."}
                       Вопрос должен быть конкретным и проверять понимание темы.
                   """,
                   userMessage: "Сгенерируй вопрос по теме: \(theme)"
               )
        guard let data = text.data(using: .utf8),
              let json = try? JSONDecoder().decode(CardResponse.self, from: data)
        else {
            throw SwiftMindError.invalidData
            
        }
        return Card(
            id: UUID(),
            themeId: UUID(),
            question: json.question,
            answer: json.answer,
            interval: 1,
            easeFactor: 2.5,
            repetitions: 0,
            nextReviewDate: Date()
        )
    }
    
    func evaluateAnswer(_ answer: String, for card: Card) async throws -> EvaluationResult {
        let text = try await sendMessage(
            system: """
                       Ты преподаватель Swift. Оцени ответ пользователя по шкале от 0 до 5.
                           Отвечай ТОЛЬКО в формате JSON: {"score": 4, "feedback": "Объяснение..."}
                           Без лишнего текста.
                   """,
            userMessage: """
                Вопрос: \(card.question)
                Правильный ответ: \(card.answer)
                Ответ пользователя: \(answer)
                
                Оцени ответ и верни JSON.
            """
               )
        guard let data = text.data(using: .utf8),
              let json = try? JSONDecoder().decode(EvaluationResponse.self, from: data) else {
            throw SwiftMindError.invalidData
        }
        return EvaluationResult(score: json.score, feedback: json.feedback)
        
    }
}
