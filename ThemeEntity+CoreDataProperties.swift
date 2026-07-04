//
//  ThemeEntity+CoreDataProperties.swift
//  SwiftMind
//
//  Created by uluana_roshina on 30.06.2026.
//
//

public import Foundation
public import CoreData


public typealias ThemeEntityCoreDataPropertiesSet = NSSet

extension ThemeEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ThemeEntity> {
        return NSFetchRequest<ThemeEntity>(entityName: "ThemeEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var icon: String?

}

extension ThemeEntity : Identifiable {

}
