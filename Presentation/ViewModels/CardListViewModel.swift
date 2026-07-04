//
//  CardListViewModel.swift
//  SwiftMind
//
//  Created by uluana_roshina on 01.07.2026.
//
import Foundation
import Combine

@MainActor
final class CardListViewModel: ObservableObject {
    @Published var cards: [Card] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    let themeId: UUID
    private let repository: CardRepositoryProtocol
    private let aiService: AIServiceProtocol
    
    init(themeId: UUID, repository: CardRepositoryProtocol, aiService: AIServiceProtocol) {
        self.repository = repository
        self.themeId = themeId
        self.aiService = aiService
    }
    
    func loadCards() {
        isLoading = true
        errorMessage = nil
            do {
                self.cards = try repository.fetchCards(for: themeId )
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
    }
    
    func addCard(_ card: Card) {
        do {
            try repository.save(card)
            loadCards()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func deleteCard(_ card: Card) {
        do {
            try repository.delete(card)
            loadCards()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func generateCard(for theme: String) async {
        do {
            var card = try await aiService.generateQuestion(for: theme)
            card.themeId = themeId
            try repository.save(card)
                    loadCards()
        } catch {
            errorMessage = error.localizedDescription
        }
        
    }
}
