//
//  DependencyFactory.swift
//  SwiftMind
//
//  Created by uluana_roshina on 30.06.2026.
//
import Foundation
import CoreData

final class DependencyFactory {
    static let shared = DependencyFactory()
    private init() {}
    
    private let context = PersistenceController.shared.container.viewContext
    
    lazy var cardRepository: CardRepositoryProtocol = CardRepository(context: context)
    lazy var themeRepository: ThemeRepositoryProtocol = ThemeRepository(context: context)
    lazy var aiService: AIServiceProtocol = MockAIService()
    lazy var notificationService: NotificationServiceProtocol = NotificationService()
    
    func makeReviewCardUseCase() -> ReviewCardUseCase {
        ReviewCardUseCase(cardRepository: cardRepository, aiService: aiService, notificationService: notificationService)
    }
    func makeThemeListViewModel() -> ThemeListViewModel {
        ThemeListViewModel(repository: themeRepository, aiService: aiService, cardRepository: cardRepository)
    }
    func makeCardListViewModel(themeId: UUID) -> CardListViewModel {
        CardListViewModel(themeId: themeId, repository: cardRepository, aiService: aiService)
    }

    func makeReviewCardViewModel() -> ReviewCardViewModel {
        ReviewCardViewModel(cardRepository: cardRepository, aiService: aiService, notificationService: notificationService)
    }
}

