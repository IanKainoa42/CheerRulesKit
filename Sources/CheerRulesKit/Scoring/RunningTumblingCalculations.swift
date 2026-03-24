//
//  RunningTumblingCalculations.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

// MARK: - Running Tumbling Calculations

public struct RunningTumblingCalculations {
    /// Calculate running tumbling degree of difficulty (0-0.5)
    /// MOST performs Advanced Level Appropriate = 0.3
    /// MOST performs Elite Level Appropriate = 0.5
    /// If thresholds not met, returns 0.0
    public static func runningDoD(teamSize: Int, passes: [RunningPass]) -> Double {
        guard let thresholds = UnitedTumblingRubric.row(forAthleteCount: teamSize) else {
            return 0.0
        }

        // Group passes by skill ID and find best participation for each skill
        let bestBySkill = Dictionary(grouping: passes) { $0.skillId }
            .compactMapValues { (group: [RunningPass]) -> RunningPass? in
                group.max { $0.participants < $1.participants }
            }

        // Find best skill where MOST performs Advanced or Elite
        let mostPasses = bestBySkill.values.filter { pass in
            pass.participants >= thresholds.most && pass.tier.isAdvancedOrElite
        }

        // Prefer Elite over Advanced for higher score
        if mostPasses.contains(where: { $0.tier == SkillTier.elite }) {
            return 0.5  // Elite Level Appropriate by MOST
        } else if mostPasses.contains(where: { $0.tier == SkillTier.advanced }) {
            return 0.3  // Advanced Level Appropriate by MOST
        }

        return 0.0  // No threshold met
    }

    /// Calculate running tumbling max participation (0-0.5)
    /// MAX performs Level skill = 0.3
    /// MAX performs Advanced Level Appropriate = 0.5
    public static func runningMaxParticipation(teamSize: Int, passes: [RunningPass]) -> Double {
        guard let thresholds = UnitedTumblingRubric.row(forAthleteCount: teamSize) else {
            return 0.0
        }

        // Filter for qualifying skills (Advanced or Elite for full credit, Level for partial)
        let advancedOrElitePasses = passes.filter { $0.tier.isAdvancedOrElite }
        let levelPasses = passes.filter { $0.tier == .level }

        // Calculate cumulative unique athletes for Advanced/Elite
        let advancedOrEliteAthletes = advancedOrElitePasses.reduce(into: Set<String>()) {
            $0.formUnion($1.athleteIDs)
        }

        let levelAthletes = levelPasses.reduce(into: Set<String>()) {
            $0.formUnion($1.athleteIDs)
        }

        // Check if Advanced/Elite coverage meets MAX threshold
        if advancedOrEliteAthletes.count >= thresholds.max {
            return 0.5  // Advanced/Elite by MAX
        }

        // Check if total coverage (Advanced/Elite + Level) meets MAX threshold
        let allParticipatingAthletes = advancedOrEliteAthletes.union(levelAthletes)

        if allParticipatingAthletes.count >= thresholds.max {
            return 0.3  // Level skill by MAX (fallback)
        }

        return 0.0  // No threshold met
    }

    /// Calculate complete running tumbling score
    public static func calculateRunningTumblingScore(passes: [RunningPass], teamSize: Int) -> CategoryScore {
        // Find maximum participant count among level appropriate skills
        let levelAppropriatePasses = passes.filter { $0.isLevelAppropriate }
        let maxLevelAppropriateParticipants = levelAppropriatePasses.map { $0.participants }.max() ?? 0

        let difficultyScore = StandingTumblingCalculations.standingTumblingDifficulty(
            teamSize: teamSize,
            maxLevelAppropriateParticipants: maxLevelAppropriateParticipants
        )
        let degreeOfDifficulty = runningDoD(teamSize: teamSize, passes: passes)
        let maxParticipation = runningMaxParticipation(teamSize: teamSize, passes: passes)

        return CategoryScore(
            difficulty: difficultyScore.rawValue,
            degreeOfDifficulty: degreeOfDifficulty,
            maxParticipationBonus: maxParticipation,
            maxDifficulty: ScoringConstants.maxRunningDifficulty,
            maxDegreeOfDifficulty: 0.5,
            maxParticipationBonusPossible: 0.5
        )
    }
}
