//
//  ReviewCardUseCase.swift
//  SwiftMind
//
//  Created by uluana_roshina on 30.06.2026.
//
import Foundation

final class ReviewCardUseCase {
    private let cardRepository: CardRepositoryProtocol
    private let aiService: AIServiceProtocol
    private let notificationService: NotificationServiceProtocol
    
    init(cardRepository: CardRepositoryProtocol, aiService: AIServiceProtocol, notificationService: NotificationServiceProtocol) {
        self.cardRepository = cardRepository
        self.aiService = aiService
        self.notificationService = notificationService
    }
    
    func execute(card: Card, userAnswer: String) async throws -> EvaluationResult {
        let evaluation = try await aiService.evaluateAnswer(userAnswer, for: card)
        let updatedCard = SM2Algorithm.calculate(card: card, quality: evaluation.score)
        notificationService.cancelReview(for: card)
        try cardRepository.update(updatedCard)
        notificationService.scheduleReview(for: updatedCard)
        return evaluation
    }
}
