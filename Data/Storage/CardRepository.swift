//
//  CardRepository.swift
//  SwiftMind
//
//  Created by uluana_roshina on 30.06.2026.
//
import Foundation
import CoreData

extension Card {
    init(from entity: CardEntity) {
        self.id = entity.id ?? UUID()
        self.themeId = entity.themeId ?? UUID()
        self.question = entity.question ?? ""
        self.answer = entity.answer ?? ""
        self.interval = Int(entity.interval)
        self.easeFactor = entity.easeFactor
        self.repetitions = Int(entity.repetitions)
        self.nextReviewDate = entity.nextReviewDate ?? Date()
    }
}
final class CardRepository: CardRepositoryProtocol {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    private func update(_ entity: CardEntity, from card: Card) {
        entity.id = card.id
        entity.themeId = card.themeId
        entity.question = card.question
        entity.answer = card.answer
        entity.interval = Int16(card.interval)
        entity.easeFactor = card.easeFactor
        entity.repetitions = Int16(card.repetitions)
        entity.nextReviewDate = card.nextReviewDate
    }
    func fetchCards(for themeId: UUID) throws -> [Card] {
        let request = CardEntity.fetchRequest()
        request.predicate = NSPredicate(format: "themeId == %@", themeId as CVarArg)
        let entities = try context.fetch(request)
        return entities.map{Card(from: $0)}
    }
    
    func fetchDueCards(for themeId: UUID) -> [Card] {
        let request = CardEntity.fetchRequest()
        request.predicate = NSPredicate(format: "themeId == %@", themeId as CVarArg)
        guard let entities = try? context.fetch(request) else {
            return []
        }
        return entities.filter{ ($0.nextReviewDate ?? Date()) <= Date()}.map{ Card(from:$0)}
    }
    func save(_ card: Card) throws {
        let entity = CardEntity(context: context)
        update(entity, from: card)
        try context.save()
    }
    
    func update(_ card: Card) throws {
        let request = CardEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", card.id as CVarArg)
        guard let entity = try context.fetch(request).first else {
            throw SwiftMindError.invalidData
        }
        update(entity, from: card)
        try context.save()
        }
    func delete(_ card: Card) throws {
        let request = CardEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", card.id as CVarArg)
        guard let entity = try context.fetch(request).first else {
            throw SwiftMindError.invalidData
        }
        context.delete(entity)
        try context.save()
    }
}
