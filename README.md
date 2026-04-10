# CheerRulesKit

A pure Swift package containing cheerleading scoring logic, rubric data, and domain rules. Extracted from the CheerCenter iOS app with zero dependencies on UIKit, SwiftUI, or Core Data.

## Requirements

- Swift 5.9+
- iOS 16+ / macOS 13+

## Installation

Add to your `Package.swift`:

```swift
dependencies: [
    .package(path: "../CheerRulesKit")
]
```

Or via URL once hosted:

```swift
dependencies: [
    .package(url: "https://github.com/your-org/CheerRulesKit.git", from: "0.1.0")
]
```

## What's Included

### Scoring Calculations

Each scoring category has its own calculator struct with static methods:

- **`StandingTumblingCalculations`** -- Difficulty (MOST/MAJORITY thresholds), DoD with spillover logic (0-1.0)
- **`RunningTumblingCalculations`** -- Difficulty, DoD (0-0.5), max participation (0-0.5)
- **`StuntsCalculations`** -- Difficulty (3.5-4.5), DoD (0-0.8), max participation (0-0.7)
- **`PyramidCalculations`** -- Difficulty ranges (2.5-4.0), no DoD or MP
- **`TossesAndJumpsCalculations`** -- Toss difficulty (1.0-2.0), jump difficulty (0.5-2.0)

### Rubric Data

- **`UnitedTumblingRubric`** -- Tumbling & jump quantity thresholds (Majority/Most/Max) by team size
- **`UnitedBuildingRubric`** -- Building quantity thresholds (stunt groups, toss groups, pyramid requirements)

### Models

- **Input types**: `StandingPass`, `RunningPass`, `StuntSkill`, `TossSkill`, `JumpSkill`, `PyramidSkill`, `SkillSnapshot`, `TeamSnapshot`
- **Result types**: `CategoryScore`, `RoutineScore`, `ScoringReadiness`, `QuantityStatus`
- **Enums**: `SkillTier`, `SkillCategory`, `SkillTag`, `PerformanceStatus`, `JumpBlockType`
- **Rules**: `ScoringParticipationRules`, `ScoringConstants`, `ScoringRules`

## Usage

```swift
import CheerRulesKit

// Calculate standing tumbling score
let passes = [
    StandingPass(skillId: "1", skillName: "Back Tuck", tier: .elite,
                 participants: 12, isLevelAppropriate: true)
]
let score = StandingTumblingCalculations.calculateStandingTumblingScore(
    passes: passes, teamSize: 20)

print("Difficulty: \(score.difficulty)")
print("DoD: \(score.degreeOfDifficulty)")
print("Total: \(score.total)")

// Look up rubric thresholds
if let row = UnitedTumblingRubric.row(forAthleteCount: 20) {
    print("Majority: \(row.majority), Most: \(row.most), Max: \(row.max)")
}
```
