//
//  SwiftMindTests.swift
//  SwiftMindTests
//
//  Created by uluana_roshina on 29.06.2026.
//
@testable import SwiftMind
import XCTest

final class MockNotificationService: NotificationServiceProtocol {
    var scheduledCards: [Card] = []
    var cancelledCards: [Card] = []
    
    func requestPermission() async -> Bool {
        return true
    }
    
    func scheduleReview(for card: Card) {
        scheduledCards.append(card)
    }
    
    func cancelReview(for card: Card) {
        cancelledCards.append(card)
    }
}

final class MockCardRepository: CardRepositoryProtocol {
    var cards: [Card] = []
    
    func fetchCards(for themeId: UUID) throws -> [Card] {
        cards.filter { $0.themeId == themeId }

    }
    
    func save(_ card: Card) throws {
        cards.append(card)
    }
    
    func update(_ card: Card) throws {
        if let index = cards.firstIndex(where: { $0.id == card.id }) {
            cards[index] = card

            
        }
        }
    
    func delete(_ card: Card) throws {
        if let index = cards.firstIndex(where: { $0.id == card.id }) {
            cards.remove(at: index)
            }
    }
    func fetchDueCards(for themeId: UUID) -> [Card] {
        cards.filter {$0.themeId == themeId}
    }
}


@MainActor
final class ReviewCardUseCaseTests: XCTestCase {
    
    func test_execute_updatesCardAndSchedulesNotification() async throws {
        
        let mockRepository = MockCardRepository()
        let mockAI = MockAIService()
        let mockNotification = MockNotificationService()
        let useCase = ReviewCardUseCase(
            cardRepository: mockRepository,
            aiService: mockAI,
            notificationService: mockNotification
        )
        let card = Card(id: UUID(), themeId: UUID(), question: "Q", answer: "A",
                        interval: 1, easeFactor: 2.5, repetitions: 0, nextReviewDate: Date())
        mockRepository.cards = [card]
        
        let evaluation = try await useCase.execute(card: card, userAnswer: "мой ответ")
        
        XCTAssertEqual(evaluation.score, 4)
        XCTAssertEqual(mockRepository.cards.first?.repetitions, 1)
        XCTAssertEqual(mockNotification.scheduledCards.count, 1)
        XCTAssertEqual(mockNotification.cancelledCards.count, 1)
    }
    func test_submitAnswer_whenAIFails_setsErrorMessage() async throws {
        let mockAI = MockAIService()
        mockAI.shouldFail = true
        let viewModel = ReviewCardViewModel(
            cardRepository: MockCardRepository(),
            aiService: mockAI,
            notificationService: MockNotificationService()
        )
        let card = Card.init(id: UUID(), themeId: UUID(), question: "Q", answer: "A", interval: 1, easeFactor: 2.5, repetitions: 0, nextReviewDate: Date())
        viewModel.currentCard = card
        
        viewModel.userAnswer = "мой ответ"
        await viewModel.submitAnswer()
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertNil(viewModel.evaluation)
    }
}
