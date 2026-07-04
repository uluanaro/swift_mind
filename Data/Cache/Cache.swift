//
//  Cache.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//
import Foundation

actor Cache<Key: Hashable, Value> {
    private struct CacheEntry {
        let value : Value
        let expiry: Date
    }
    private var storage: [Key: CacheEntry] = [:]
    private let ttl: TimeInterval
    
    init(ttl: TimeInterval = 300) {
        self.ttl = ttl
    }
    
    func get(_ key: Key) -> Value? {
        guard let entry = storage[key] else {
            return nil
        }
        if Date() > entry.expiry {
            storage.removeValue(forKey: key)
            return nil
        }
        return entry.value
    }
    
    func set(_ key: Key, value: Value) {
        let expiration = Date().addingTimeInterval(ttl)
        storage[key] = CacheEntry(value: value, expiry: expiration)
    }
}
