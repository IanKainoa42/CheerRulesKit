//
//  UnitedBuildingRubric.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

/// Defines the "United Scoring System" rubric for building skills.
/// This includes Stunt Quantity, Pyramid Difficulty, and other readiness checks.
public struct UnitedBuildingRubric {
    // MARK: - Stunt Quantity (Building Quantity Chart)

    public struct StuntQuantityRow: Sendable {
        public let athleteRange: ClosedRange<Int>
        public let majorityGroups: Int
        public let mostGroups: Int
        public let maxGroups: Int

        public init(athleteRange: ClosedRange<Int>, majorityGroups: Int, mostGroups: Int, maxGroups: Int) {
            self.athleteRange = athleteRange
            self.majorityGroups = majorityGroups
            self.mostGroups = mostGroups
            self.maxGroups = maxGroups
        }
    }

    public static let stuntQuantityTable: [StuntQuantityRow] = [
        .init(athleteRange: 5...11, majorityGroups: 1, mostGroups: 2, maxGroups: 3),
        .init(athleteRange: 12...17, majorityGroups: 2, mostGroups: 3, maxGroups: 4),
        .init(athleteRange: 18...22, majorityGroups: 3, mostGroups: 4, maxGroups: 5),
        .init(athleteRange: 23...30, majorityGroups: 4, mostGroups: 5, maxGroups: 6),
        .init(athleteRange: 31...38, majorityGroups: 5, mostGroups: 6, maxGroups: 7),
    ]

    public static func row(forAthleteCount n: Int) -> StuntQuantityRow? {
        stuntQuantityTable.first { $0.athleteRange.contains(n) }
    }

    // MARK: - Toss Quantity

    public struct TossQuantityRow: Sendable {
        public let athleteRange: ClosedRange<Int>
        public let majorityGroups: Int  // "Majority" of team (50% + 1)

        public init(athleteRange: ClosedRange<Int>, majorityGroups: Int) {
            self.athleteRange = athleteRange
            self.majorityGroups = majorityGroups
        }
    }

    public static let tossQuantityTable: [TossQuantityRow] = [
        .init(athleteRange: 5...11, majorityGroups: 1),
        .init(athleteRange: 12...17, majorityGroups: 2),
        .init(athleteRange: 18...22, majorityGroups: 3),
        .init(athleteRange: 23...30, majorityGroups: 4),
        .init(athleteRange: 31...38, majorityGroups: 5),
    ]

    public static func tossRow(forAthleteCount n: Int) -> TossQuantityRow? {
        tossQuantityTable.first { $0.athleteRange.contains(n) }
    }

    // MARK: - Pyramid Difficulty (skills & structures)

    public struct PyramidDifficultyRequirement: Sendable {
        public let label: String  // "Low", "Mid", "High"
        public let minScore: Double  // 2.5, 3.0, 3.5 etc
        public let requiredSkills: Int  // 2 / 3 / 4 skills
        public let requiredStructures: Int  // always 2 in current rubric

        public init(label: String, minScore: Double, requiredSkills: Int, requiredStructures: Int) {
            self.label = label
            self.minScore = minScore
            self.requiredSkills = requiredSkills
            self.requiredStructures = requiredStructures
        }
    }

    public static let pyramidRequirements: [PyramidDifficultyRequirement] = [
        .init(label: "Low", minScore: 2.5, requiredSkills: 2, requiredStructures: 2),
        .init(label: "Mid", minScore: 3.0, requiredSkills: 3, requiredStructures: 2),
        .init(label: "High", minScore: 3.5, requiredSkills: 4, requiredStructures: 2),
    ]
}
