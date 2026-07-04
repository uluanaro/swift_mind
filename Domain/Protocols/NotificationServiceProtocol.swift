//
//  NotificationServiceProtocol.swift
//  SwiftMind
//
//  Created by uluana_roshina on 02.07.2026.
//
protocol NotificationServiceProtocol {
    func requestPermission() async -> Bool
    func scheduleReview(for card: Card)
    func cancelReview(for card: Card)
}
