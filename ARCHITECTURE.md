# PRIME — Architecture

## Style

MVVM + composition-root DI + repository/service boundaries. Async/await. SwiftData for persistence.

```
SwiftUI View  →  ViewModel  →  Service  →  Repository  →  SwiftData
```

Views do not own business rules. Services own write use-cases (especially XP). Repositories isolate ModelContext.

## Composition root

`AppContainer` (`PRIME/App/DI/AppContainer.swift`) builds:

- `ModelContainer` / main `ModelContext`
- Repositories (profile, character, life areas, settings)
- `XPService`, `LifeAreaScoringService`, `SeedService`
- `AIProvider` (default `DisconnectedAIProvider`)

Injected via `EnvironmentValues.appContainer`. App entry: `PRIMEApp`.

## Navigation

`RootView` gates onboarding on `UserProfile.onboardingCompleted`.  
`MainTabView` hosts five Russian tabs.

## XP anti-double-award

All XP mutations go through `XPService.award(sourceKey:amount:reason:)`.

1. Check `XPAwardLedgerStore.hasAward(sourceKey:)`
2. If present → `.alreadyAwarded` (no XP change)
3. Else insert ledger row (unique `sourceKey`) and bump character total XP / level via `LevelCurve`

Never award XP directly on models from a View.

## Life-area scores

`LifeAreaScoringService`:

- Latest signal per key
- Weighted average, values clamped 0…100
- No signals → baseline **50** (deterministic neutral)
- No randomness

## AI

`AIProvider` protocol only. Disconnected implementation throws `AIProviderError.notConnected`. UI must show honest empty/error states.

## Folder map

See `PRIME/` under App, Core (DesignSystem, Models, Persistence, Repositories, Services), Features (Home, Development, Quests, Habits, Calendar, AI, Profile, Onboarding).

## Progress hooks

`QuestService` / `HabitService` award XP through `XPService`, then call `ProgressHooks.refreshAchievements` which builds `AchievementEvaluationContext` (level, total XP, completed quests, best habit streak) and unlocks catalog entries once.

## Testing

`PRIMETests` covers XP idempotency, level curve, life-area scoring, habit streaks, rank thresholds, achievement unlocks — runnable on Mac via ⌘U.
