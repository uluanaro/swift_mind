//
//  SwiftMindError.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//
import Foundation

public enum SwiftMindError: LocalizedError {
    case invalidData
    case invalidURL
    case invalidResponse
    case invalidRequest
    case networkError(Error)
    case claudeError(Error)
    
    public var errorDescription: String? {
        switch self {
        case .invalidData:
            return "Неверные данные"
        case .invalidURL:
            return "Неверный URL"
        case .invalidResponse:
            return "Неверный ответ сервера"
        case .invalidRequest:
            return "Неверный запрос"
        case .networkError(let error):
            return "Ошибка сети: \(error.localizedDescription)"
        case .claudeError(let error):
            return "Ошибка Claude: \(error.localizedDescription)"
        }
    }
}
