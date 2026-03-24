//
//  ScoringConstants.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

// MARK: - Scoring Constants

/// Constants used throughout the scoring system
public enum ScoringConstants {
    public static let maxStandingDifficulty = 3.0
    public static let maxRunningDifficulty = 3.0
    public static let maxStuntsDifficulty = 4.5
    public static let levelAppropriateString = "Level Appropriate"
    public static let unknownSection = "Unknown"

    // Performance thresholds
    public static let lowPerformanceThreshold = 70.0
    public static let highPerformanceThreshold = 90.0

    // Team size thresholds
    public static let smallTeamThreshold = 12

    // DoD thresholds
    public static let lowDoDThreshold = 0.3
    public static let mediumDoDThreshold = 0.5
    public static let highDoDThreshold = 0.7
}

// MARK: - Difficulty Scores

/// Difficulty scores for standing tumbling
public enum DifficultyScore: Double, CaseIterable, Sendable {
    case base = 1.5
    case low = 2.0
    case mid = 2.5
    case high = 3.0
}

/// Stunt difficulty scores
public enum StuntDifficultyScore: Double, CaseIterable, Sendable {
    case two = 3.5  // MOST performs 2 different level skills
    case three = 4.0  // MOST performs 3 different level skills
    case four = 4.5  // MOST performs 4 different level skills
}

/// Toss difficulty scores
public enum TossDifficultyScore: Double, CaseIterable, Sendable {
    case none = 1.0  // Doesn't meet requirements (minimum score)
    case anywhere = 1.5  // MAJORITY performs level toss anywhere in routine
    case sameSection = 2.0  // MAJORITY performs level toss in same section
}

/// Jump difficulty scores based on block configuration and variety
/// - minimum: Less than 2 jumps (0.5 points)
/// - twoJumps: 2 jumps only (1.5 points)
/// - threeWithoutVariety: 3 jumps with only 1 jump type (1.5 points)
/// - threeWithVariety: 3 jumps by MAX with 2+ different types (2.0 points)
public enum JumpDifficultyScore: Int, CaseIterable, Sendable {
    case minimum = 0  // Less than 2 jumps
    case twoJumps = 1  // 2 jumps (any variety)
    case threeWithoutVariety = 2  // 3 jumps, only 1 type (no variety)
    case threeWithVariety = 3  // 3 jumps by MAX, 2+ different types

    /// The actual point value for this difficulty level
    public var score: Double {
        switch self {
        case .minimum: return 0.5
        case .twoJumps: return 1.5
        case .threeWithoutVariety: return 1.5
        case .threeWithVariety: return 2.0
        }
    }
}

// MARK: - Participation Bands

/// Participation bands for scoring
public enum ParticipationBand: Sendable {
    case majority
    case most
    case max
}

// MARK: - DoD Band Key

/// Key for DoD point mapping
public struct DoDBandKey: Hashable, Sendable {
    public let passNumber: Int  // 1 or 2
    public let tier: SkillTier
    public let band: ParticipationBand

    public init(passNumber: Int, tier: SkillTier, band: ParticipationBand) {
        self.passNumber = passNumber
        self.tier = tier
        self.band = band
    }
}

/// Scoring rule tables and utility functions
public struct ScoringRules {
    /// DoD point mapping based on official rubric for standing tumbling
    public static let standingDoDPoints: [DoDBandKey: Double] = [
        // Pass 1 (MAJORITY)
        DoDBandKey(passNumber: 1, tier: .level, band: .majority): 0.2,
        DoDBandKey(passNumber: 1, tier: .advanced, band: .majority): 0.4,
        DoDBandKey(passNumber: 1, tier: .elite, band: .majority): 0.4,

        // Pass 2 (MOST)
        DoDBandKey(passNumber: 2, tier: .advanced, band: .most): 0.4,
        DoDBandKey(passNumber: 2, tier: .elite, band: .most): 0.6,
    ]

    /// Determine if a section is a pyramid section
    public static func isPyramidSection(_ sectionName: String?) -> Bool {
        guard let sectionName = sectionName else { return false }
        return sectionName.lowercased().contains("pyramid")
    }
}

// MARK: - Utility Extensions

extension Comparable {
    /// Clamp a value to a closed range
    public func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
