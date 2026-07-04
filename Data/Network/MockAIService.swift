//
//  MockAIService.swift
//  SwiftMind
//
//  Created by uluana_roshina on 02.07.2026.
//
import Foundation

final class MockAIService: AIServiceProtocol {
    var stubbedEvaluation = EvaluationResult(score: 4, feedback: "Хороший ответ, но забыла упомянуть про потокобезопасность")
    var shouldFail = false
    
    func generateQuestion(for theme: String) async throws -> Card {
        try? await Task.sleep(for: .seconds(2))
        if shouldFail {
            throw SwiftMindError.invalidResponse
        }
        let card = Card(
            id: UUID(),
            themeId: UUID(),
            question: "Чем отличается struct от class в Swift?",
            answer: "Struct — value type, копируется при передаче. Class — reference type, передаётся по ссылке. Struct быстрее и безопаснее, class нужен для наследования и общего состояния.",
            interval: 1,
            easeFactor: 2.5,
            repetitions: 0,
            nextReviewDate: Date()
           
        )
        return card
    }
    
    func evaluateAnswer(_ answer: String, for card: Card)
 async throws -> EvaluationResult {
     try? await Task.sleep(for: .seconds(2))
        if shouldFail {
            throw SwiftMindError.invalidResponse
        }
        return stubbedEvaluation
    }
}
