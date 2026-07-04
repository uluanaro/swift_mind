//
//  SM2Algorithm.swift
//  SwiftMind
//
//  Created by uluana_roshina on 30.06.2026.
//
import Foundation

struct SM2Algorithm {
    static func calculate(card: Card, quality: Int) -> Card {
        var updatedCard = card
        if quality < 1 {
            updatedCard.repetitions = 0
            updatedCard.interval = 1
        } else {
            switch updatedCard.repetitions {
            case 0:  updatedCard.interval = 1
            case 1:  updatedCard.interval = 6
            default: updatedCard.interval = Int(Double(updatedCard.interval) * updatedCard.easeFactor)
            }
            updatedCard.repetitions += 1
        }
        
        let newEase = updatedCard.easeFactor + 0.1 - Double(2 - quality) * (0.08 + Double(2 - quality) * 0.02)
        updatedCard.easeFactor = max(1.3, newEase)
        
        updatedCard.nextReviewDate = Calendar.current.date(byAdding: .day, value:updatedCard.interval, to: Date()) ?? Date()
        
        return updatedCard
    }
}
