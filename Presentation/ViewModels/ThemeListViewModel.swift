//
//  ThemeListViewModel.swift
//  SwiftMind
//
//  Created by uluana_roshina on 01.07.2026.
//
import Foundation
import Combine

@MainActor
final class ThemeListViewModel: ObservableObject {
    @Published var themes: [Theme] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    private let repository: ThemeRepositoryProtocol
    private let cardRepository: CardRepositoryProtocol
    private let aiService: AIServiceProtocol
    
    init(repository: ThemeRepositoryProtocol, aiService: AIServiceProtocol, cardRepository: CardRepositoryProtocol) {
        self.repository = repository
        self.aiService = aiService
        self.cardRepository = cardRepository
    }
    
    func loadThemes() {
        isLoading = true
        errorMessage = nil
            do {
                self.themes = try repository.fetchAll()
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
    }
    
    func addTheme(_ theme: Theme) {
        do {
            try repository.save(theme)
            loadThemes()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func deleteTheme(_ theme: Theme) {
        do {
            try repository.delete(theme)
            loadThemes()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func generateCardForEachTheme() async {
        guard !themes.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        
        do {
            let cards = try await withThrowingTaskGroup(of: Card.self) { group in
                themes.forEach { theme in
                    group.addTask { [aiService] in
                        var card = try await aiService.generateQuestion(for: theme.name)
                        card.themeId = theme.id
                        return card
                    }
                    }
                var collected: [Card] = []
                for try await card in group {
                    collected.append(card)
                }
                return collected
                }
            for card in cards {
                try cardRepository.save(card)
            }
            loadThemes()
            } catch {
                errorMessage = error.localizedDescription
        }
        isLoading = false
        
        
        }
    }

