//
//  ThemeRepositoryProtocol.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//
import Foundation

protocol ThemeRepositoryProtocol {
    func fetchAll() throws -> [Theme]
    func save(_ theme: Theme) throws
    func delete(_ theme: Theme) throws
}
