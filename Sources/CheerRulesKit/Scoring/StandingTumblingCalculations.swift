//
//  StandingTumblingCalculations.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

// MARK: - Standing Tumbling Calculations

public struct StandingTumblingCalculations {
    /// Calculate standing tumbling difficulty score
    /// Based on maximum participant count performing level appropriate skills
    public static func standingTumblingDifficulty(teamSize: Int, maxLevelAppropriateParticipants: Int)
        -> DifficultyScore {
        guard let thresholds = UnitedTumblingRubric.row(forAthleteCount: teamSize) else {
            return .low  // Default if team size is out of range
        }

        if maxLevelAppropriateParticipants >= thresholds.most {
            return .high  // 3.0 - MOST performs Level Appropriate Skill
        } else if maxLevelAppropriateParticipants >= thresholds.majority {
            return .mid  // 2.5 - MAJORITY performs Level Appropriate Skills
        } else {
            return .low  // 2.0 - Less than MAJORITY performs Level Appropriate skills
        }
    }

    /// Determine participation band for given count
    public static func participationBand(
        for participants: Int, thresholds: UnitedTumblingRubric.QuantityRow
    ) -> ParticipationBand? {
        if participants >= thresholds.max { return .max }
        if participants >= thresholds.most { return .most }
        if participants >= thresholds.majority { return .majority }
        return nil
    }

    /// Calculate standing tumbling degree of difficulty
    /// Skill A: MAJORITY performs Level Appropriate = 0.2 OR Advanced/Elite = 0.4
    /// Skill B: MOST performs Advanced = 0.4 OR Elite = 0.6
    /// Maximum total: 1.0 point
    /// Spillover: Excess athletes from Skill B can count toward Skill A threshold
    public static func standingDoD(teamSize: Int, passes: [StandingPass]) -> Double {
        guard let thresholds = UnitedTumblingRubric.row(forAthleteCount: teamSize) else {
            return 0.0
        }

        // Group passes by skill ID and union athleteIDs for spillover logic
        let groupedBySkill = Dictionary(grouping: passes) { $0.skillId }
        let bestBySkill = groupedBySkill.compactMapValues { (group: [StandingPass]) -> StandingPass? in
            group.max { a, b in
                if a.tier == .level && (b.tier == .advanced || b.tier == .elite) {
                    return true
                }
                if (a.tier == .advanced || a.tier == .elite) && b.tier == .level {
                    return false
                }
                if a.tier == .advanced && b.tier == .elite {
                    return true
                }
                if a.tier == .elite && b.tier == .advanced {
                    return false
                }
                return a.participants < b.participants
            }
        }

        var skillAScore = 0.0
        var skillBScore = 0.0
        var skillBUsed: String?
        var skillBAthleteIDs: Set<String> = []
        var skillBExcessAthletes: Int = 0

        // Calculate Skill B FIRST: Find best skill where MOST or higher performs it (must be Advanced or Elite)
        let mostPasses = bestBySkill.values.filter { pass in
            guard let group = groupedBySkill[pass.skillId] else { return false }
            let unionedAthleteIDs = group.reduce(into: Set<String>()) { $0.formUnion($1.athleteIDs) }
            let unionedCount = unionedAthleteIDs.count
            let band = Self.participationBand(for: unionedCount, thresholds: thresholds)
            return (band == .most || band == .max)
                && (pass.tier == .advanced || pass.tier == .elite)
        }

        if let bestMostPass = mostPasses.max(by: { a, b in
            if a.tier == .advanced && b.tier == .elite {
                return true
            }
            if a.tier == .elite && b.tier == .advanced {
                return false
            }
            guard let groupA = groupedBySkill[a.skillId], let groupB = groupedBySkill[b.skillId] else {
                return a.participants < b.participants
            }
            let unionedA = groupA.reduce(into: Set<String>()) { $0.formUnion($1.athleteIDs) }.count
            let unionedB = groupB.reduce(into: Set<String>()) { $0.formUnion($1.athleteIDs) }.count
            return unionedA < unionedB
        }) {
            if bestMostPass.tier == .advanced {
                skillBScore = 0.4
            } else if bestMostPass.tier == .elite {
                skillBScore = 0.6
            }
            skillBUsed = bestMostPass.skillId

            if let group = groupedBySkill[bestMostPass.skillId] {
                let unionedAthleteIDs = group.reduce(into: Set<String>()) { $0.formUnion($1.athleteIDs) }
                skillBAthleteIDs = unionedAthleteIDs
                let unionedCount = unionedAthleteIDs.count
                if unionedCount > thresholds.most {
                    skillBExcessAthletes = unionedCount - thresholds.most
                }
            }
        }

        // Calculate Skill A SECOND: Find best skill where MAJORITY or higher performs it (with spillover from Skill B)
        let majorityPasses = bestBySkill.values.filter { pass in
            guard pass.skillId != skillBUsed else { return false }

            guard let group = groupedBySkill[pass.skillId] else { return false }
            let skillAAthleteIDs = group.reduce(into: Set<String>()) { $0.formUnion($1.athleteIDs) }
            let skillACount = skillAAthleteIDs.count

            let athletesNotInSkillA = skillBAthleteIDs.subtracting(skillAAthleteIDs)
            let actualExcessAthletes = min(skillBExcessAthletes, athletesNotInSkillA.count)
            let totalWithSpillover = skillACount + actualExcessAthletes
            let band = Self.participationBand(for: totalWithSpillover, thresholds: thresholds)
            return band == .majority || band == .most || band == .max
        }

        if let bestMajorityPass = majorityPasses.max(by: { a, b in
            if a.tier == .level && (b.tier == .advanced || b.tier == .elite) {
                return true
            }
            if (a.tier == .advanced || a.tier == .elite) && b.tier == .level {
                return false
            }
            guard let groupA = groupedBySkill[a.skillId], let groupB = groupedBySkill[b.skillId] else {
                return a.participants < b.participants
            }
            let athleteIDsA = groupA.reduce(into: Set<String>()) { $0.formUnion($1.athleteIDs) }
            let athleteIDsB = groupB.reduce(into: Set<String>()) { $0.formUnion($1.athleteIDs) }
            let excessA = min(skillBExcessAthletes, skillBAthleteIDs.subtracting(athleteIDsA).count)
            let excessB = min(skillBExcessAthletes, skillBAthleteIDs.subtracting(athleteIDsB).count)
            let countA = athleteIDsA.count + excessA
            let countB = athleteIDsB.count + excessB
            return countA < countB
        }) {
            if bestMajorityPass.tier == .level {
                skillAScore = 0.2
            } else if bestMajorityPass.tier == .advanced || bestMajorityPass.tier == .elite {
                skillAScore = 0.4
            }
        }

        let totalDoD = skillAScore + skillBScore
        return min(totalDoD, 1.0)  // Cap at 1.0
    }

    /// Calculate complete standing tumbling score
    public static func calculateStandingTumblingScore(passes: [StandingPass], teamSize: Int)
        -> CategoryScore {
        let levelAppropriatePasses = passes.filter { $0.isLevelAppropriate }
        let maxLevelAppropriateParticipants =
            levelAppropriatePasses.map { $0.participants }.max() ?? 0

        let difficultyScore = Self.standingTumblingDifficulty(
            teamSize: teamSize,
            maxLevelAppropriateParticipants: maxLevelAppropriateParticipants
        )
        let difficulty = difficultyScore.rawValue
        let degreeOfDifficulty = Self.standingDoD(teamSize: teamSize, passes: passes)

        return CategoryScore(
            difficulty: difficulty,
            degreeOfDifficulty: degreeOfDifficulty,
            maxParticipationBonus: 0.0,
            maxDifficulty: ScoringConstants.maxStandingDifficulty,
            maxDegreeOfDifficulty: 1.0,
            maxParticipationBonusPossible: 0.0
        )
    }
}
