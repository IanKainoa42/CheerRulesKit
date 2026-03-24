//
//  CheerRulesKit.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

/// CheerRulesKit provides pure cheerleading scoring logic, rubric data,
/// and domain rules extracted from the CheerCenter app.
///
/// This package contains no UI or persistence dependencies -- only
/// `Foundation` is required.
///
/// ## Scoring Categories
///
/// - ``StandingTumblingCalculations`` -- Standing tumbling difficulty, DoD, and spillover logic
/// - ``RunningTumblingCalculations`` -- Running tumbling difficulty, DoD, and max participation
/// - ``StuntsCalculations`` -- Stunt difficulty, DoD, and max participation
/// - ``TossesAndJumpsCalculations`` -- Toss and jump difficulty scoring
/// - ``PyramidCalculations`` -- Pyramid difficulty ranges
///
/// ## Rubric Data
///
/// - ``UnitedTumblingRubric`` -- Tumbling & jump quantity thresholds
/// - ``UnitedBuildingRubric`` -- Building (stunt/pyramid/toss) quantity thresholds
///
/// ## Models
///
/// Input data models (``StandingPass``, ``RunningPass``, ``StuntSkill``, etc.)
/// and result types (``CategoryScore``, ``RoutineScore``, ``ScoringReadiness``).
public enum CheerRulesKit {
    /// The current version of CheerRulesKit.
    public static let version = "0.1.0"
}
