//
//  ThemeRepository.swift
//  SwiftMind
//
//  Created by uluana_roshina on 30.06.2026.
//
import Foundation
import CoreData

extension Theme {
    init(from entity: ThemeEntity) {
        self.id = entity.id ?? UUID()
        self.name = entity.name ?? ""
        self.icon = entity.icon ?? ""
    }
}
final class ThemeRepository: ThemeRepositoryProtocol {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func fetchAll() throws -> [Theme] {
        let request = ThemeEntity.fetchRequest()
        let entities = try context.fetch(request)
        return entities.map{Theme(from: $0)}
        
    }
    
    func save(_ theme: Theme) throws {
        let entity = ThemeEntity(context: context)
        entity.id = theme.id
        entity.name = theme.name
        entity.icon = theme.icon
        try context.save()
    }
    
    func delete(_ theme: Theme) throws {
        let request = ThemeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", theme.id as CVarArg)
        guard let entity = try context.fetch(request).first else { throw SwiftMindError.invalidRequest}
        context.delete(entity)
        try context.save()
    }
}

