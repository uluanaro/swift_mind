//
//  ReviewCardView.swift
//  SwiftMind
//
//  Created by uluana_roshina on 01.07.2026.
//
import SwiftUI

struct ReviewCardView: View {
    let themeId: UUID
    
    @StateObject private var viewModel: ReviewCardViewModel
    
    
    init(themeId: UUID) {
        self.themeId = themeId
        _viewModel = StateObject(wrappedValue: DependencyFactory.shared.makeReviewCardViewModel())
    }
    
    @State private var showReview = false
    
    var body: some View {
        Group {
            Text(viewModel.currentCard?.question ?? "Загрузка...")
            TextField("Введи ответ", text: $viewModel.userAnswer)
            Button("Проверить") {
                Task { await viewModel.submitAnswer() }
            }
            if let evaluation = viewModel.evaluation {
                Text("Оценка: \(evaluation.score)/5")
                Text(evaluation.feedback)
            }
            
        }.task { viewModel.loadNextCard(for: themeId) }
    }
}
