//
//  CardListView.swift
//  SwiftMind
//
//  Created by uluana_roshina on 01.07.2026.
//
import SwiftUI

struct CardListView: View {
    let theme: Theme
    
    @StateObject private var viewModel: CardListViewModel
    
    init(theme: Theme) {
        self.theme = theme
        _viewModel = StateObject(wrappedValue: DependencyFactory.shared.makeCardListViewModel(themeId: theme.id))
    }
    @State private var showReview = false
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
            } else if let error = viewModel.errorMessage {
                Text(error)
            } else {
                List {
                    ForEach(viewModel.cards) { card in
                        Text(card.question)
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { index in
                            viewModel.deleteCard(viewModel.cards[index])
                        }
                    }
                }
            }
        }
        .navigationDestination(isPresented: $showReview) {
            ReviewCardView(themeId: theme.id)
        }
        .navigationTitle(theme.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Повторять") {
                    showReview = true
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Сгенерировать") {
                    Task {
                        await viewModel.generateCard(for: theme.name)
                    }
                }
            }
        }
        
        .task { viewModel.loadCards() }
    }
}
