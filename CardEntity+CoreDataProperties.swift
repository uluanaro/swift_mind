//
//  CardEntity+CoreDataProperties.swift
//  SwiftMind
//
//  Created by uluana_roshina on 30.06.2026.
//
//

public import Foundation
public import CoreData


public typealias CardEntityCoreDataPropertiesSet = NSSet

extension CardEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CardEntity> {
        return NSFetchRequest<CardEntity>(entityName: "CardEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var themeId: UUID?
    @NSManaged public var question: String?
    @NSManaged public var answer: String?
    @NSManaged public var interval: Int16
    @NSManaged public var easeFactor: Double
    @NSManaged public var repetitions: Int16
    @NSManaged public var nextReviewDate: Date?

}

extension CardEntity : Identifiable {

}
