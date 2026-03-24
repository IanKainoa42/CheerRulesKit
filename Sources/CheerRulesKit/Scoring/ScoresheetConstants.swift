//
//  ScoresheetConstants.swift
//  CheerRulesKit
//
//  United Scoring System 2025-2026 scoresheet constants.
//  Extracted from ScoreBin.
//

import Foundation

/// Judge-facing scoresheet constants for the United Scoring System 2025-2026.
/// Provides deduction values, score maximums/minimums, and level-aware functions.
public enum ScoresheetConstants {

    // MARK: - Score Range

    /// Defines a valid range for score input with step size for validation.
    public struct ScoreRange: Sendable {
        public let min: Double
        public let max: Double
        public let step: Double

        public init(min: Double, max: Double, step: Double) {
            self.min = min
            self.max = max
            self.step = step
        }

        /// Returns whether the given value falls within the valid range
        public func isValid(_ value: Double) -> Bool {
            value >= min && value <= max
        }
    }

    // MARK: - Deduction Values

    public enum Deductions {
        public static let athleteFall: Double = 0.15
        public static let majorAthleteFall: Double = 0.25
        public static let buildingBobble: Double = 0.25
        public static let buildingFall: Double = 0.75
        public static let majorBuildingFall: Double = 1.25
        public static let boundaryViolation: Double = 0.05
        public static let timeLimitViolation: Double = 0.05
    }

    // MARK: - Deduction Labels

    public enum DeductionLabels {
        public static let athleteFalls = "Athlete Falls"
        public static let majorAthleteFalls = "Major Athlete Falls"
        public static let buildingBobbles = "Building Bobbles"
        public static let buildingFalls = "Building Falls"
        public static let majorBuildingFalls = "Major Building Falls"
    }

    // MARK: - Score Maximums

    public enum Maximums {
        // Building
        public static let stuntDifficulty: Double = 4.5
        public static let stuntExecution: Double = 4.0
        public static let stuntDriverDegree: Double = 0.8
        public static let stuntDriverMaxPart: Double = 0.7
        public static let stuntTotal: Double = 10.0

        public static let pyramidDifficulty: Double = 4.0
        public static let pyramidExecution: Double = 4.0
        public static let pyramidTotal: Double = 8.0

        public static let tossDifficulty: Double = 2.0
        public static let tossExecution: Double = 2.0
        public static let tossTotal: Double = 4.0

        public static let buildingTotal: Double = 22.0

        // Tumbling
        public static let standingDifficulty: Double = 3.0
        public static let standingExecution: Double = 4.0
        public static let standingDrivers: Double = 1.0
        public static let standingTotal: Double = 8.0

        public static let runningDifficulty: Double = 3.0
        public static let runningExecution: Double = 4.0
        public static let runningDrivers: Double = 0.5
        public static let runningDriverMaxPart: Double = 0.5
        public static let runningTotal: Double = 8.0

        public static let jumpsDifficulty: Double = 2.0
        public static let jumpsExecution: Double = 2.0
        public static let jumpsTotal: Double = 4.0

        public static let tumblingTotal: Double = 20.0

        // Overall
        public static let danceDifficulty: Double = 1.0
        public static let danceExecution: Double = 1.0
        public static let danceTotal: Double = 2.0

        public static let formations: Double = 2.0
        public static let creativity: Double = 2.0
        public static let showmanship: Double = 2.0

        public static let overallTotal: Double = 8.0

        // Grand total
        public static let maxScore: Double = 50.0

        // Level 1 specific (no tosses)
        public static let level1BuildingTotal: Double = 18.0
        public static let level1MaxScore: Double = 46.0
    }

    // MARK: - Score Minimums

    public enum Minimums {
        public static let stuntDifficulty: Double = 2.5
        public static let stuntExecution: Double = 2.8
        public static let pyramidDifficulty: Double = 2.0
        public static let pyramidExecution: Double = 2.8
        public static let tossDifficulty: Double = 0.5
        public static let tossExecution: Double = 1.3
        public static let jumpsDifficulty: Double = 0.5
        public static let jumpsExecution: Double = 1.3
        public static let standingDifficulty: Double = 1.5
        public static let standingExecution: Double = 2.8
        public static let runningDifficulty: Double = 1.5
        public static let runningExecution: Double = 2.8
        public static let danceDifficulty: Double = 0.5
        public static let danceExecution: Double = 0.5
        public static let formations: Double = 1.0
        public static let creativity: Double = 1.5
        public static let showmanship: Double = 1.0
    }

    // MARK: - Score Ranges

    public static let stuntDifficultyRange = ScoreRange(min: 2.5, max: 4.5, step: 0.5)
    public static let stuntExecutionRange = ScoreRange(min: 2.8, max: 4.0, step: 0.1)
    public static let stuntDriverDegreeRange = ScoreRange(min: 0, max: 0.8, step: 0.1)
    public static let stuntDriverMaxPartRange = ScoreRange(min: 0, max: 0.7, step: 0.1)

    public static let pyramidDifficultyRange = ScoreRange(min: 2.0, max: 4.0, step: 0.1)
    public static let pyramidExecutionRange = ScoreRange(min: 2.8, max: 4.0, step: 0.1)

    public static let tossDifficultyRange = ScoreRange(min: 1.0, max: 2.0, step: 0.5)
    public static let tossExecutionRange = ScoreRange(min: 1.3, max: 2.0, step: 0.1)

    public static let standingDifficultyRange = ScoreRange(min: 1.5, max: 3.0, step: 0.5)
    public static let standingExecutionRange = ScoreRange(min: 2.8, max: 4.0, step: 0.1)
    public static let standingDriversRange = ScoreRange(min: 0, max: 1.0, step: 0.1)

    public static let runningDifficultyRange = ScoreRange(min: 1.5, max: 3.0, step: 0.5)
    public static let runningExecutionRange = ScoreRange(min: 2.8, max: 4.0, step: 0.1)
    public static let runningDriversRange = ScoreRange(min: 0, max: 0.5, step: 0.1)
    public static let runningDriverMaxPartRange = ScoreRange(min: 0, max: 0.5, step: 0.1)

    public static let jumpsDifficultyRange = ScoreRange(min: 0.5, max: 2.0, step: 0.5)
    public static let jumpsExecutionRange = ScoreRange(min: 1.3, max: 2.0, step: 0.1)

    public static let danceDifficultyRange = ScoreRange(min: 0.5, max: 1.0, step: 0.1)
    public static let danceExecutionRange = ScoreRange(min: 0.5, max: 1.0, step: 0.1)
    public static let formationsRange = ScoreRange(min: 1.0, max: 2.0, step: 0.1)

    public static let creativityRange = ScoreRange(min: 1.5, max: 2.0, step: 0.01)
    public static let showmanshipRange = ScoreRange(min: 1.0, max: 2.0, step: 0.01)

    // MARK: - Level-Aware Functions

    /// Returns whether tosses are allowed for a given level
    public static func isTossAllowed(forLevel level: String?) -> Bool {
        level != "L1"
    }

    /// Returns the maximum building score for a given level
    public static func buildingMax(forLevel level: String?) -> Double {
        level == "L1" ? Maximums.level1BuildingTotal : Maximums.buildingTotal
    }

    /// Returns the maximum total score for a given level
    public static func maxScore(forLevel level: String?) -> Double {
        level == "L1" ? Maximums.level1MaxScore : Maximums.maxScore
    }
}
