//
//  CardRepositoryProtocol.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//

import Foundation

protocol CardRepositoryProtocol {
    func fetchCards(for themeId: UUID) throws -> [Card]
    func save(_ card: Card) throws
    func update(_ card: Card) throws
    func delete(_ card: Card) throws
    func fetchDueCards(for themeId: UUID) -> [Card]
}
