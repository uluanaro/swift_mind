//
//  ReviewCardViewModel.swift
//  SwiftMind
//
//  Created by uluana_roshina on 01.07.2026.
//
import Foundation
import Combine

@MainActor
final class ReviewCardViewModel: ObservableObject {
    @Published var currentCard: Card?
    @Published var userAnswer: String = ""
    @Published var evaluation: EvaluationResult?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    private let cardRepository: CardRepositoryProtocol
    private let reviewCardUseCase: ReviewCardUseCase
    private let notificationService: NotificationServiceProtocol
    
    init(cardRepository: CardRepositoryProtocol,
         aiService: AIServiceProtocol, notificationService: NotificationServiceProtocol) {
        self.cardRepository = cardRepository
        self.notificationService = notificationService
        self.reviewCardUseCase = ReviewCardUseCase(cardRepository: cardRepository, aiService: aiService, notificationService: notificationService)
    }

    func loadNextCard(for themeId: UUID) {
        currentCard = cardRepository.fetchDueCards(for: themeId).first
        
    }
    
    func submitAnswer() async {
        guard let card = currentCard else { return }
        isLoading = true
        do {
            evaluation = try await reviewCardUseCase.execute(
                card: card,
                userAnswer: userAnswer
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
            
        }
    }
