//
//  StudySession.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//
import Foundation

struct StudySession: Codable {
    let id: UUID
    let date: Date
    let cardsReviewed: Int
    let correctAnswers: Int
}
