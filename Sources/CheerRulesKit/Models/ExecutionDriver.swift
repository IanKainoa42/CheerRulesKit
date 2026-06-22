//
//  ExecutionDriver.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-06-21.
//

import Foundation

/// A single execution-score driver — the sub-criterion a judge deducts against
/// within a category's execution range (e.g. "Landings" under Standing
/// Tumbling). Distinct from the score *drivers* (Degree of Difficulty, Max
/// Participation) in `ScoresheetConstants`.
///
/// Source of truth for the per-category sets is the United score sheet; the
/// values mirror CheerCenter's execution input (start values + max per-driver
/// deductions). Promoted into the kit so every app shares one definition.
public struct ExecutionDriver: Identifiable, Hashable, Sendable, Codable {
    /// Stable key, namespaced by category (e.g. "standingTumbling.landings").
    /// Safe to persist — never reuse a key for a different driver.
    public let key: String
    /// Display name as it appears on the score sheet ("Body Control").
    public let name: String
    /// The maximum deduction this driver can take off the category's execution
    /// start value.
    public let maxDeduction: Double

    public init(key: String, name: String, maxDeduction: Double) {
        self.key = key
        self.name = name
        self.maxDeduction = maxDeduction
    }

    public var id: String { key }
}

public extension SkillCategory {
    /// The execution-score start value for this category (United score sheet).
    var executionStartValue: Double {
        switch self {
        case .stunts, .pyramid, .standingTumbling, .runningTumbling:
            return 4.0
        case .tosses, .jumps:
            return 2.0
        }
    }

    /// The ordered execution drivers a judge scores for this category, with
    /// each driver's maximum deduction. Mirrors CheerCenter's
    /// `ExecutionScoreInputView` / `ExecutionScoreSheet`.
    var executionDrivers: [ExecutionDriver] {
        switch self {
        case .stunts:
            return [
                ExecutionDriver(key: "stunts.bases", name: "Bases/Spotters", maxDeduction: 0.3),
                ExecutionDriver(key: "stunts.top", name: "Top Person", maxDeduction: 0.3),
                ExecutionDriver(key: "stunts.transitions", name: "Transitions/Dismounts", maxDeduction: 0.3),
                ExecutionDriver(key: "stunts.sync", name: "Synchronization", maxDeduction: 0.3),
            ]
        case .pyramid:
            return [
                ExecutionDriver(key: "pyramid.bases", name: "Bases/Spotters", maxDeduction: 0.3),
                ExecutionDriver(key: "pyramid.top", name: "Top Person", maxDeduction: 0.3),
                ExecutionDriver(key: "pyramid.transitions", name: "Transitions/Dismounts", maxDeduction: 0.3),
                ExecutionDriver(key: "pyramid.sync", name: "Synchronization", maxDeduction: 0.3),
            ]
        case .tosses:
            return [
                ExecutionDriver(key: "tosses.top", name: "Top Person", maxDeduction: 0.3),
                ExecutionDriver(key: "tosses.bases", name: "Bases/Spotters", maxDeduction: 0.3),
                ExecutionDriver(key: "tosses.height", name: "Height", maxDeduction: 0.1),
            ]
        case .jumps:
            return [
                ExecutionDriver(key: "jumps.legs", name: "Leg Placement", maxDeduction: 0.3),
                ExecutionDriver(key: "jumps.arms", name: "Arm Placement", maxDeduction: 0.3),
                ExecutionDriver(key: "jumps.sync", name: "Synchronization", maxDeduction: 0.1),
            ]
        case .standingTumbling:
            return [
                ExecutionDriver(key: "standingTumbling.approach", name: "Approach", maxDeduction: 0.3),
                ExecutionDriver(key: "standingTumbling.bodyControl", name: "Body Control", maxDeduction: 0.3),
                ExecutionDriver(key: "standingTumbling.landings", name: "Landings", maxDeduction: 0.3),
                ExecutionDriver(key: "standingTumbling.sync", name: "Synchronization", maxDeduction: 0.3),
            ]
        case .runningTumbling:
            return [
                ExecutionDriver(key: "runningTumbling.approach", name: "Approach", maxDeduction: 0.3),
                ExecutionDriver(key: "runningTumbling.bodyControl", name: "Body Control", maxDeduction: 0.3),
                ExecutionDriver(key: "runningTumbling.landings", name: "Landings", maxDeduction: 0.3),
                ExecutionDriver(key: "runningTumbling.sync", name: "Synchronization", maxDeduction: 0.3),
            ]
        }
    }
}

public extension ExecutionDriver {
    /// Look up a driver by its stable key across every category (for rendering a
    /// stored key whose category may have since changed).
    static func byKey(_ key: String) -> ExecutionDriver? {
        SkillCategory.allCases.lazy.flatMap(\.executionDrivers).first { $0.key == key }
    }
}
