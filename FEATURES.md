# PRIME — Features readiness (full TZ)

Все пункты **в scope v1** помечены Done (source). **Mac smoke** обязателен для runtime (Simulator / Face ID / Photos / Notifications / ⌘U).

| Feature | Status | Mac smoke |
|---------|--------|-----------|
| Design system + Dynamic Type tokens | Done (source) | Visual / a11y |
| 5 RU tabs + onboarding + wipe → re-onboarding | Done (source) | Yes |
| Hybrid Home + **configurable card order** | Done (source) | Reorder + relaunch |
| Life wheel + 8 areas + signals | Done (source) | Yes |
| Goals / Quests / Habits / Calendar | Done (source) | Yes |
| RPG XP anti-double-award + ranks | Done (source) | Yes |
| Achievements unlock hooks | Done (source) | Yes |
| **Skill tree** (level/XP/quests/streak/achievement) | Done (source) | Recalculate unlocks |
| **Titles + personal rewards (no shop currency)** | Done (source) | Yes |
| Fitness + programs/journal/PR + **body measurements** | Done (source) | Yes |
| Nutrition + expanded product seed + macros | Done (source) | Yes |
| Finance + budget remaining + **savings estimate** | Done (source) | Yes |
| Learning + sessions/XP + **study notes** | Done (source) | Yes |
| Appearance / Social / Mental (tags+chart) / Lifestyle | Done (source) | Yes |
| Visual Progress + **before/after compare UI** | Done (source) | Photos |
| Analytics aggregates (labeled non-forecast) | Done (source) | Yes |
| **UserNotifications** toggles (habits/tasks/workouts/events) | Done (source) | Grant permission |
| App lock LocalAuthentication + auto-lock | Done (source) | Face ID / passcode |
| Backup exclusion + privacy + AI share gates | Done (source) | Yes |
| AI Center mentors + local history + vision/function hooks (disconnected) | Done (source) | No fake replies |
| Swift Charts MetricChart polish | Done (source) | Yes |
| Full local wipe (double confirm) | Done (source) | Yes |

## Out of v1 (explicit)

| Item | Status |
|------|--------|
| Connected OpenAI / server AI | **Not in v1** (by brief) |
| Shop currency / IAP | **Not in v1** (brief: no mandatory shop currency) |
| HealthKit / iCloud sync / backend | **Not in v1** |

## Mac-only leftovers (cannot finish on Linux cloud)

1. `xcodegen generate` → build → Simulator run  
2. Face ID / passcode unlock runtime  
3. PhotosPicker import + on-disk image preview  
4. UNUserNotificationCenter permission + delivered notifications  
5. XCTest suite ⌘U  
6. Dynamic Type / Charts visual QA  

## Tests (⌘U)

XP, scoring, streaks, ranks/achievements, skills catalog, titles, dashboard order, savings forecast, macros, finance, AI gates, backup exclusion, wipe phrase, analytics note.
