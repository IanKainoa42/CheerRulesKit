//
//  ScoringDataModels.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

// MARK: - Skill Tiers

/// Skill difficulty tiers
public enum SkillTier: String, CaseIterable, Sendable {
    case level = "Level"
    case advanced = "Advanced"
    case elite = "Elite"

    public var isAdvancedOrElite: Bool {
        self == .advanced || self == .elite
    }

    /// Convert difficulty string to SkillTier
    public static func from(difficulty: String) -> SkillTier {
        let lowercased = difficulty.lowercased()

        // Check for Elite first (most specific)
        if lowercased.contains("elite") {
            return .elite
        }
        // Then check for Advanced
        else if lowercased.contains("advanced") {
            return .advanced
        }
        // Default to Level
        else {
            return .level
        }
    }
}

// MARK: - Skill Tags

/// Tags that classify skill attributes for scoring purposes
public enum SkillTag: Hashable, Sendable {
    // MARK: - Structural Categories
    case stunt
    case tumbling
    case jump
    case toss
    case pyramid

    // MARK: - Level & Difficulty
    case level(Int)
    case difficulty(String)  // "Elite", "Advanced", "Level Appropriate"

    // MARK: - Stunt Attributes
    case coed
    case assisted  // "with bracer"
    case inversion
    case release
    case dismount

    // MARK: - Position/Height
    case groundLevel
    case waistLevel
    case prepLevel
    case extendedLevel

    // MARK: - Movement
    case twist(Double)  // 0.25, 0.5, 1.0, 2.0
    case rotation(String)  // "forward", "backward"

    // MARK: - Specific Skill Types
    case ticToc
    case switchUp
    case lib
    case bodyPosition

    // MARK: - Tumbling Specific
    case standing
    case running
}

// MARK: - Skill Type

/// Broad classification of skill types for deduction applicability
public enum SkillType: Sendable {
    case tumbling
    case stunting
    case jumping
    case dancing
    case other
}

// MARK: - Input Snapshots

/// Snapshot of skill data for pure calculations
public struct SkillSnapshot: Sendable {
    public let name: String
    public let difficulty: String?
    public let sectionName: String?
    public let stuntGroupHasMembers: Bool
    public let athleteCount: Int
    public let groupCount: Int
    public let athleteIDs: Set<String>
    public let tags: Set<SkillTag>

    public init(
        name: String,
        difficulty: String? = nil,
        sectionName: String? = nil,
        stuntGroupHasMembers: Bool = false,
        athleteCount: Int = 0,
        groupCount: Int = 0,
        athleteIDs: Set<String> = [],
        tags: Set<SkillTag> = []
    ) {
        self.name = name
        self.difficulty = difficulty
        self.sectionName = sectionName
        self.stuntGroupHasMembers = stuntGroupHasMembers
        self.athleteCount = athleteCount
        self.groupCount = groupCount
        self.athleteIDs = athleteIDs
        self.tags = tags
    }
}

/// Snapshot of team data for pure calculations
public struct TeamSnapshot: Sendable {
    public let size: Int
    public let skills: [SkillSnapshot]
    public let jumpBlockConfiguration: JumpBlockConfiguration?

    public init(size: Int, skills: [SkillSnapshot], jumpBlockConfiguration: JumpBlockConfiguration? = nil) {
        self.size = size
        self.skills = skills
        self.jumpBlockConfiguration = jumpBlockConfiguration
    }
}

// MARK: - Scoring Data Models

/// Standing tumbling pass with participation data
public struct StandingPass: Sendable {
    public let skillId: String
    public let skillName: String
    public let tier: SkillTier
    public let participants: Int
    public let isLevelAppropriate: Bool
    public let athleteIDs: Set<String>  // Track individual athletes for spillover logic

    public init(
        skillId: String, skillName: String, tier: SkillTier, participants: Int,
        isLevelAppropriate: Bool, athleteIDs: Set<String> = []
    ) {
        self.skillId = skillId
        self.skillName = skillName
        self.tier = tier
        self.participants = participants
        self.isLevelAppropriate = isLevelAppropriate
        self.athleteIDs = athleteIDs
    }
}

/// Running tumbling pass with participation data
public struct RunningPass: Sendable {
    public let skillId: String
    public let skillName: String
    public let tier: SkillTier
    public let participants: Int
    public let isLevelAppropriate: Bool
    public let athleteIDs: Set<String>

    public init(
        skillId: String, skillName: String, tier: SkillTier, participants: Int,
        isLevelAppropriate: Bool, athleteIDs: Set<String> = []
    ) {
        self.skillId = skillId
        self.skillName = skillName
        self.tier = tier
        self.participants = participants
        self.isLevelAppropriate = isLevelAppropriate
        self.athleteIDs = athleteIDs
    }
}

/// Stunt skill with participation data
public struct StuntSkill: Sendable {
    public let skillId: String
    public let skillName: String
    public let tier: SkillTier
    public let participants: Int
    public let isLevelAppropriate: Bool

    public init(
        skillId: String, skillName: String, tier: SkillTier, participants: Int,
        isLevelAppropriate: Bool
    ) {
        self.skillId = skillId
        self.skillName = skillName
        self.tier = tier
        self.participants = participants
        self.isLevelAppropriate = isLevelAppropriate
    }
}

/// Toss skill with participation and section data
public struct TossSkill: Sendable {
    public let skillId: String
    public let skillName: String
    public let tier: SkillTier
    public let participants: Int
    public let isLevelAppropriate: Bool
    public let sectionName: String

    public init(
        skillId: String, skillName: String, tier: SkillTier, participants: Int,
        isLevelAppropriate: Bool, sectionName: String
    ) {
        self.skillId = skillId
        self.skillName = skillName
        self.tier = tier
        self.participants = participants
        self.isLevelAppropriate = isLevelAppropriate
        self.sectionName = sectionName
    }
}

/// Jump skill with participation data
public struct JumpSkill: Sendable {
    public let skillId: String
    public let skillName: String
    public let tier: SkillTier
    public let participants: Int
    public let isLevelAppropriate: Bool

    public init(
        skillId: String, skillName: String, tier: SkillTier, participants: Int,
        isLevelAppropriate: Bool
    ) {
        self.skillId = skillId
        self.skillName = skillName
        self.tier = tier
        self.participants = participants
        self.isLevelAppropriate = isLevelAppropriate
    }
}

/// Pyramid skill with participation data
public struct PyramidSkill: Sendable {
    public let skillId: String
    public let skillName: String
    public let tier: SkillTier
    public let participants: Int
    public let isLevelAppropriate: Bool

    public init(
        skillId: String, skillName: String, tier: SkillTier, participants: Int,
        isLevelAppropriate: Bool
    ) {
        self.skillId = skillId
        self.skillName = skillName
        self.tier = tier
        self.participants = participants
        self.isLevelAppropriate = isLevelAppropriate
    }
}

// MARK: - Score Result Models

/// Represents scoring guidance and recommendations for coaches
public struct ScoringGuidance: Sendable {
    public let id: UUID
    public let category: String
    public let message: String
    public let priority: Priority

    public enum Priority: String, CaseIterable, Sendable {
        case high = "High"
        case medium = "Medium"
        case low = "Low"
    }

    public init(category: String, message: String, priority: Priority) {
        self.id = UUID()
        self.category = category
        self.message = message
        self.priority = priority
    }
}

/// Represents the difficulty and degree of difficulty for a specific category
public struct CategoryScore: Sendable {
    public let difficulty: Double
    public let degreeOfDifficulty: Double
    public let maxParticipationBonus: Double
    public let maxDifficulty: Double
    public let maxDegreeOfDifficulty: Double
    public let maxParticipationBonusPossible: Double

    public init(
        difficulty: Double,
        degreeOfDifficulty: Double,
        maxParticipationBonus: Double = 0.0,
        maxDifficulty: Double,
        maxDegreeOfDifficulty: Double,
        maxParticipationBonusPossible: Double = 0.0
    ) {
        self.difficulty = difficulty
        self.degreeOfDifficulty = degreeOfDifficulty
        self.maxParticipationBonus = maxParticipationBonus
        self.maxDifficulty = maxDifficulty
        self.maxDegreeOfDifficulty = maxDegreeOfDifficulty
        self.maxParticipationBonusPossible = maxParticipationBonusPossible
    }

    public var total: Double { difficulty + degreeOfDifficulty + maxParticipationBonus }
    public var maxTotal: Double {
        maxDifficulty + maxDegreeOfDifficulty + maxParticipationBonusPossible
    }
    public var percentage: Double { maxTotal > 0 ? (total / maxTotal) * 100 : 0 }

    // Performance analysis properties
    public var isMaximized: Bool { percentage >= 95.0 }
    public var needsImprovement: Bool { percentage < 70.0 }

    public var status: String {
        if isMaximized {
            return "Maximized"
        } else if needsImprovement {
            return "Needs Improvement"
        } else {
            return "Good"
        }
    }
}

/// Represents the complete scoring breakdown for a routine
public struct RoutineScore: Sendable {
    public let standingTumbling: CategoryScore
    public let runningTumbling: CategoryScore
    public let stunts: CategoryScore
    public let tosses: CategoryScore
    public let jumps: CategoryScore
    public let pyramid: CategoryScore

    public init(
        standingTumbling: CategoryScore,
        runningTumbling: CategoryScore,
        stunts: CategoryScore,
        tosses: CategoryScore,
        jumps: CategoryScore,
        pyramid: CategoryScore
    ) {
        self.standingTumbling = standingTumbling
        self.runningTumbling = runningTumbling
        self.stunts = stunts
        self.tosses = tosses
        self.jumps = jumps
        self.pyramid = pyramid
    }

    public var totalScore: Double {
        standingTumbling.total + runningTumbling.total + stunts.total + tosses.total + jumps.total
            + pyramid.total
    }

    public var maxPossibleScore: Double {
        standingTumbling.maxTotal + runningTumbling.maxTotal + stunts.maxTotal + tosses.maxTotal
            + jumps.maxTotal + pyramid.maxTotal
    }

    public var overallPercentage: Double {
        maxPossibleScore > 0 ? (totalScore / maxPossibleScore) * 100 : 0
    }
}

// MARK: - Readiness Models

/// Status of a specific quantity metric (e.g., Stunt Quantity)
public struct QuantityStatus: Sendable {
    public let current: Int
    public let required: Int
    public let label: String  // e.g., "Majority", "Most", "Max"
    public let isComplete: Bool
    public let progress: Double

    public init(current: Int, required: Int, label: String) {
        self.current = current
        self.required = required
        self.label = label
        self.isComplete = current >= required
        self.progress = required > 0 ? min(Double(current) / Double(required), 1.0) : 0.0
    }
}

/// Represents the readiness status for all scoring categories
public struct ScoringReadiness: Sendable {
    // Stunts
    public let stuntQuantity: QuantityStatus
    public let stuntDifficultySkillsByMost: QuantityStatus
    public let stuntDegreeOfDifficulty: QuantityStatus
    public let stuntMaxParticipation: QuantityStatus

    // Standing Tumbling
    public let standingTumblingMajoritySync: QuantityStatus
    public let standingTumblingMost: QuantityStatus

    // Running Tumbling
    public let runningTumblingCumulative: QuantityStatus
    public let runningTumblingMostSync: QuantityStatus

    // Tosses
    public let tossQuantity: QuantityStatus

    // Jumps
    public let jumpQuantity: QuantityStatus

    // Pyramids
    public let pyramidSkillsCount: QuantityStatus
    public let pyramidStructuresCount: QuantityStatus

    public init(
        stuntQuantity: QuantityStatus,
        stuntDifficultySkillsByMost: QuantityStatus,
        stuntDegreeOfDifficulty: QuantityStatus,
        stuntMaxParticipation: QuantityStatus,
        standingTumblingMajoritySync: QuantityStatus,
        standingTumblingMost: QuantityStatus,
        runningTumblingCumulative: QuantityStatus,
        runningTumblingMostSync: QuantityStatus,
        tossQuantity: QuantityStatus,
        jumpQuantity: QuantityStatus,
        pyramidSkillsCount: QuantityStatus,
        pyramidStructuresCount: QuantityStatus
    ) {
        self.stuntQuantity = stuntQuantity
        self.stuntDifficultySkillsByMost = stuntDifficultySkillsByMost
        self.stuntDegreeOfDifficulty = stuntDegreeOfDifficulty
        self.stuntMaxParticipation = stuntMaxParticipation
        self.standingTumblingMajoritySync = standingTumblingMajoritySync
        self.standingTumblingMost = standingTumblingMost
        self.runningTumblingCumulative = runningTumblingCumulative
        self.runningTumblingMostSync = runningTumblingMostSync
        self.tossQuantity = tossQuantity
        self.jumpQuantity = jumpQuantity
        self.pyramidSkillsCount = pyramidSkillsCount
        self.pyramidStructuresCount = pyramidStructuresCount
    }

    public var overallProgress: Double {
        let metrics = [
            stuntQuantity,
            standingTumblingMajoritySync,
            standingTumblingMost,
            runningTumblingCumulative,
            runningTumblingMostSync,
            tossQuantity,
            jumpQuantity,
            pyramidSkillsCount,
            pyramidStructuresCount,
        ]
        let totalProgress = metrics.reduce(0.0) { $0 + $1.progress }
        return totalProgress / Double(metrics.count)
    }

    public var isFullyReady: Bool {
        overallProgress >= 1.0
    }
}
