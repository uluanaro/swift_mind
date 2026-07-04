# SwiftMind

![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift)
![iOS](https://img.shields.io/badge/iOS-16.0+-blue?logo=apple)
![Architecture](https://img.shields.io/badge/Architecture-Clean-green)
![Tests](https://img.shields.io/badge/Tests-XCTest-brightgreen)

**SwiftMind** is an iOS app for learning Swift through active recall — AI-generated questions and spaced repetition help you retain programming concepts more effectively than passive reading.

Unlike typical flashcard apps, SwiftMind doesn't rely on pre-written decks. Claude generates a fresh question for any topic you choose, evaluates your free-form written answer, and explains what you got right or missed — then schedules the next review at the scientifically optimal moment.

<br>

## Screenshots

| Themes | AI-generated card | Review reminders |
|---|---|---|
| ![Theme list](Screenshots/01_theme_list.png) | ![Generated card](Screenshots/02_card_generated.png) | ![Notifications](Screenshots/03_notification_permission.png) |

<br>

## Features

- **Custom themes** — organize cards into topics for structured, personal learning
- **AI-generated questions** — Claude creates a Swift question for any topic on demand
- **Free-form answers with AI evaluation** — write your answer in your own words and get a 0–5 score with feedback explaining what you got right or missed
- **Spaced repetition (SM-2 algorithm)** — cards resurface at scientifically optimal intervals based on how well you knew them
- **Push notifications** — get reminded exactly when it's time to review a card
- **Batch generation** — generate cards for every theme in parallel with a single tap (`TaskGroup`)
- **Works without an API key** — ships with a built-in mock AI service, so the full flow can be tried instantly

<br>

## Architecture

SwiftMind follows **Clean Architecture**. Dependencies always point inward — the Domain layer has no knowledge of UI, CoreData, or networking.

```
┌────────────────────────────────────────┐
│              Presentation               │
│      SwiftUI Views  +  ViewModels       │
└────────────────────┬─────────────────────┘
                      │ depends on
                      ▼
┌────────────────────────────────────────┐
│                 Domain                  │
│   Models · Protocols · Use Cases        │
│      (zero external dependencies)       │
└────────────────────▲─────────────────────┘
                      │ implements
┌────────────────────┴─────────────────────┐
│                   Data                  │
│  CoreData Repositories · ClaudeService  │
│         · MockAIService · Cache         │
└──────────────────────────────────────────┘
```

| Layer | Responsibility | Examples |
|---|---|---|
| **Domain** | Business rules, contracts | `Card`, `Theme`, `SM2Algorithm`, `CardRepositoryProtocol`, `ReviewCardUseCase` |
| **Data** | Concrete implementations | `CardRepository` (CoreData), `ClaudeService`, `MockAIService`, `NotificationService` |
| **Presentation** | UI state and rendering | `ThemeListViewModel`, `CardListView`, `ReviewCardView` |

All cross-layer dependencies are injected through protocols via a single `DependencyFactory` (Composition Root), which makes every layer independently testable and lets `MockAIService` stand in for the real Claude API during development — no API key required to run the app.

<br>

## Tech Stack

- **Swift 5.9**, **SwiftUI**
- **CoreData** for local persistence
- **Claude API** (`claude-haiku-4-5`) for question generation and answer evaluation
- **Combine** for reactive search bindings
- **async/await**, **TaskGroup** for concurrent AI requests
- **UserNotifications** for spaced-repetition reminders
- **XCTest** — unit tests for ViewModels and Use Cases with mocked dependencies

<br>

## Requirements

- Xcode 16+
- iOS 16.0+
- An Anthropic API key (**optional** — the app runs out of the box with a mock AI service)

## Setup

1. Clone the repository
2. Open `SwiftMind.xcodeproj` in Xcode
3. Build and run — the app works immediately with `MockAIService`
4. *(Optional)* To use the real Claude API: add your key in `ClaudeService.swift` and switch `DependencyFactory.aiService` from `MockAIService()` to `ClaudeService.shared`

<br>

## Testing

Unit tests cover the core business logic in isolation from UI and network:

- **`ReviewCardUseCase`** — full flow: AI evaluation → SM-2 recalculation → persistence → notification scheduling
- **`ReviewCardViewModel`** — async error handling
- Mock implementations of `AIServiceProtocol`, `CardRepositoryProtocol`, and `NotificationServiceProtocol` isolate every test from the real network and CoreData

```swift
func test_execute_updatesCardAndSchedulesNotification() async throws {
    // Given
    let mockRepository = MockCardRepository()
    let mockAI = MockAIService()
    let mockNotification = MockNotificationService()
    let useCase = ReviewCardUseCase(
        cardRepository: mockRepository,
        aiService: mockAI,
        notificationService: mockNotification
    )

    // When
    let evaluation = try await useCase.execute(card: card, userAnswer: "my answer")

    // Then
    XCTAssertEqual(evaluation.score, 4)
    XCTAssertEqual(mockRepository.cards.first?.repetitions, 1)
    XCTAssertEqual(mockNotification.scheduledCards.count, 1)
}
```

<br>

## Roadmap

- [ ] Migrate ViewModels to the `@Observable` macro
- [ ] Voice input for answers
- [ ] Voice-based study sessions
- [ ] Statistics screen with Charts (progress by theme)
- [ ] TestFlight release

<br>

## Author

Built by [Uluana](https://github.com/uluanaro) as part of an iOS learning journey — Clean Architecture, DI, Combine, concurrency, and AI integration applied end to end in a single working app.
