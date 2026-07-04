//
//  Card.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//

import Foundation

struct Card: Identifiable {
    let id: UUID
    var themeId: UUID
    let question: String
    let answer: String
    var interval: Int
    var easeFactor: Double
    var repetitions: Int
    var nextReviewDate: Date
}
