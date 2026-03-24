//
//  PerformanceStatus.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

/// Performance status for a skill execution, including deduction values and severity
public enum PerformanceStatus: String, CaseIterable, Sendable {
    case hit = "Hit"
    case athleteFall = "Athlete Fall"
    case majorAthleteFall = "Major Athlete Fall"
    case buildingBobble = "Building Bobble"
    case buildingFall = "Building Fall"
    case majorBuildingFall = "Major Building Fall"

    // Rule Violations
    case boundaryViolation = "Boundary Violation"
    case timeLimitViolation = "Time Limit Violation"
    case divisionViolation = "Division Violation"

    // Legality Infractions
    case imagePolicyUniform = "Image Policy - Uniform"
    case imagePolicyAPS = "Image Policy - APS"
    case usasfGeneralRules = "USASF General Rules"
    case usasfBuildingOutOfLevel = "USASF Building Out of Level"
    case usasfAllLevelRules = "USASF All Level Rules"

    // Special Status
    case missedSkill = "Missed Skill"
    case notAttempted = "Not Attempted"
    case multipleIssues = "Multiple Issues"

    public var id: String { rawValue }

    /// The recommended deduction value for this status
    public var recommendedDeduction: Double {
        switch self {
        case .hit:
            return 0
        case .athleteFall:
            return 0.15
        case .majorAthleteFall:
            return 0.25
        case .buildingBobble:
            return 0.25
        case .buildingFall:
            return 0.75
        case .majorBuildingFall:
            return 1.25

        // Rule Violations
        case .boundaryViolation:
            return 0.05
        case .timeLimitViolation:
            return 0.05
        case .divisionViolation:
            return 5.0

        // Legality Infractions
        case .imagePolicyUniform:
            return 0.01
        case .imagePolicyAPS:
            return 0.25
        case .usasfGeneralRules:
            return 0.05
        case .usasfBuildingOutOfLevel:
            return 0.10
        case .usasfAllLevelRules:
            return 0.50

        // Special Status
        case .missedSkill:
            return 0
        case .notAttempted:
            return 0
        case .multipleIssues:
            return 0
        }
    }

    /// Severity score (0-1) for ranking performance issues
    public var severityScore: Double {
        switch self {
        case .hit:
            return 0
        case .athleteFall:
            return 0.3
        case .majorAthleteFall:
            return 0.5
        case .buildingBobble:
            return 0.5
        case .buildingFall:
            return 0.8
        case .majorBuildingFall:
            return 1.0

        // Rule Violations
        case .boundaryViolation:
            return 0.1
        case .timeLimitViolation:
            return 0.1
        case .divisionViolation:
            return 1.0

        // Legality Infractions
        case .imagePolicyUniform:
            return 0.05
        case .imagePolicyAPS:
            return 0.3
        case .usasfGeneralRules:
            return 0.1
        case .usasfBuildingOutOfLevel:
            return 0.2
        case .usasfAllLevelRules:
            return 0.6

        // Special Status
        case .missedSkill:
            return 0
        case .notAttempted:
            return 0
        case .multipleIssues:
            return 0.7
        }
    }

    /// Whether this status represents a major fault (building fall or worse)
    public var isMajorFault: Bool {
        switch self {
        case .buildingFall, .majorBuildingFall:
            return true
        default:
            return false
        }
    }

    /// Whether this status represents a hit (successful execution)
    public var isHit: Bool {
        self == .hit
    }

    /// Whether this is a missed skill (attempted but not thrown)
    /// Missed skills count as attempts but don't count as hits and don't affect difficulty scoring
    public var isMissedSkill: Bool {
        self == .missedSkill
    }

    /// Returns the set of skill types this status can apply to
    public var applicableSkillTypes: Set<SkillType> {
        switch self {
        // Athlete falls only apply to tumbling skills
        case .athleteFall, .majorAthleteFall:
            return [.tumbling]

        // Building mistakes only apply to stunting skills (stunts, pyramids, tosses)
        case .buildingBobble, .buildingFall, .majorBuildingFall:
            return [.stunting]

        // Rule violations and legality infractions apply to all skill types
        case .boundaryViolation, .timeLimitViolation, .divisionViolation,
            .imagePolicyUniform, .imagePolicyAPS, .usasfGeneralRules,
            .usasfBuildingOutOfLevel, .usasfAllLevelRules:
            return [.tumbling, .stunting, .jumping, .dancing, .other]

        // Special statuses apply to all skill types
        case .hit, .missedSkill, .notAttempted, .multipleIssues:
            return [.tumbling, .stunting, .jumping, .dancing, .other]
        }
    }

    private static let deductionMatchTolerance = 0.005
    private static let statusOrderLookup: [PerformanceStatus: Int] = {
        Dictionary(uniqueKeysWithValues: allCases.enumerated().map { ($1, $0) })
    }()

    /// Determine the performance status that best matches a given deduction value
    public static func status(forDeduction deduction: Double, skillType: SkillType? = nil)
        -> PerformanceStatus {
        let normalized = max(0, deduction)
        if normalized <= deductionMatchTolerance {
            return .hit
        }

        let candidates = applicableStatuses(for: skillType).filter { $0.recommendedDeduction > 0 }
        guard !candidates.isEmpty else {
            return .multipleIssues
        }

        if let exact = candidates.first(where: {
            abs($0.recommendedDeduction - normalized) <= deductionMatchTolerance
        }) {
            return exact
        }

        let sortedByDistance = candidates.sorted { lhs, rhs in
            let lhsDistance = abs(lhs.recommendedDeduction - normalized)
            let rhsDistance = abs(rhs.recommendedDeduction - normalized)
            if lhsDistance != rhsDistance {
                return lhsDistance < rhsDistance
            }
            return (statusOrderLookup[lhs] ?? 0) < (statusOrderLookup[rhs] ?? 0)
        }

        return sortedByDistance.first ?? .multipleIssues
    }

    private static func applicableStatuses(for skillType: SkillType?) -> [PerformanceStatus] {
        guard let skillType else {
            return allCases
        }
        return allCases.filter { $0.applicableSkillTypes.contains(skillType) }
    }
}

// MARK: - SkillType Hashable conformance for Set usage

extension SkillType: Hashable {}
