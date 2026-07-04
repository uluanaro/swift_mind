//
//  AIServiceProtocol.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//
import Foundation

protocol AIServiceProtocol {
    func generateQuestion(for theme: String) async throws -> Card
    func evaluateAnswer(_ answer: String, for card: Card) async throws -> EvaluationResult
}
