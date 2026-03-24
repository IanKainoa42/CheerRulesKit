//
//  ParticipationRules.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

/// Defines rules for how participation is counted for different scoring categories
public enum ScoringParticipationRule: Sendable {
    case athletes
    case groups
}

/// Centralized source of truth for scoring participation rules
public struct ScoringParticipationRules {
    /// Determines the counting rule for a given category type
    /// - Parameter categoryType: The skill category
    /// - Returns: The rule to apply (count athletes or count groups)
    public static func rule(for categoryType: SkillCategory)
        -> ScoringParticipationRule {
        switch categoryType {
        case .stunts, .tosses, .pyramid:
            return .groups
        case .standingTumbling, .runningTumbling, .jumps:
            return .athletes
        }
    }

    /// Determines the minimum required entries for a category type
    /// - Parameter categoryType: The skill category
    /// - Returns: The minimum number of entries (e.g. 4 for stunts, 2 for tumbling)
    public static func minEntries(for categoryType: SkillCategory) -> Int {
        switch categoryType {
        case .stunts, .pyramid:
            return 4
        case .tosses, .standingTumbling, .runningTumbling, .jumps:
            return 2
        }
    }
}
