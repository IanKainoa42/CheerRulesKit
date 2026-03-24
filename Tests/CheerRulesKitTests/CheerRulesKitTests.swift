//
//  CheerRulesKitTests.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import XCTest
@testable import CheerRulesKit

final class CheerRulesKitTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(CheerRulesKit.version, "0.1.0")
    }

    // MARK: - Rubric Lookup Tests

    func testTumblingRubricLookup() {
        let row = UnitedTumblingRubric.row(forAthleteCount: 20)
        XCTAssertNotNil(row)
        XCTAssertEqual(row?.majority, 9)
        XCTAssertEqual(row?.most, 10)
        XCTAssertEqual(row?.max, 18)
    }

    func testBuildingRubricLookup() {
        let row = UnitedBuildingRubric.row(forAthleteCount: 20)
        XCTAssertNotNil(row)
        XCTAssertEqual(row?.majorityGroups, 3)
        XCTAssertEqual(row?.mostGroups, 4)
        XCTAssertEqual(row?.maxGroups, 5)
    }

    func testRubricLookupOutOfRange() {
        XCTAssertNil(UnitedTumblingRubric.row(forAthleteCount: 3))
        XCTAssertNil(UnitedBuildingRubric.row(forAthleteCount: 40))
    }

    // MARK: - Standing Tumbling Tests

    func testStandingTumblingDifficultyHigh() {
        let score = StandingTumblingCalculations.standingTumblingDifficulty(
            teamSize: 20, maxLevelAppropriateParticipants: 10)
        XCTAssertEqual(score, .high)
    }

    func testStandingTumblingDifficultyMid() {
        let score = StandingTumblingCalculations.standingTumblingDifficulty(
            teamSize: 20, maxLevelAppropriateParticipants: 9)
        XCTAssertEqual(score, .mid)
    }

    func testStandingTumblingDifficultyLow() {
        let score = StandingTumblingCalculations.standingTumblingDifficulty(
            teamSize: 20, maxLevelAppropriateParticipants: 5)
        XCTAssertEqual(score, .low)
    }

    // MARK: - Performance Status Tests

    func testPerformanceStatusDeductions() {
        XCTAssertEqual(PerformanceStatus.hit.recommendedDeduction, 0)
        XCTAssertEqual(PerformanceStatus.buildingFall.recommendedDeduction, 0.75)
        XCTAssertEqual(PerformanceStatus.majorBuildingFall.recommendedDeduction, 1.25)
    }

    func testPerformanceStatusFromDeduction() {
        let status = PerformanceStatus.status(forDeduction: 0.0)
        XCTAssertEqual(status, .hit)

        let fallStatus = PerformanceStatus.status(forDeduction: 0.75)
        XCTAssertEqual(fallStatus, .buildingFall)
    }

    // MARK: - Jump Block Configuration Tests

    func testJumpBlockConfigurationComplete() {
        let config = JumpBlockConfiguration(
            blockType: .triple, jump1: "Toe Touch", jump2: "Pike Jump", jump3: "Herkie")
        XCTAssertTrue(config.isComplete)
        XCTAssertTrue(config.hasVariety)
        XCTAssertEqual(config.expectedScore, 2.0)
    }

    func testJumpBlockConfigurationNoVariety() {
        let config = JumpBlockConfiguration(
            blockType: .triple, jump1: "Toe Touch", jump2: "Toe Touch", jump3: "Toe Touch")
        XCTAssertTrue(config.isComplete)
        XCTAssertFalse(config.hasVariety)
        XCTAssertEqual(config.expectedScore, 1.5)
    }

    // MARK: - Participation Rules Tests

    func testParticipationRules() {
        XCTAssertEqual(ScoringParticipationRules.rule(for: .stunts), .groups)
        XCTAssertEqual(ScoringParticipationRules.rule(for: .standingTumbling), .athletes)
    }

    // MARK: - Scoresheet Constants Tests

    func testDeductionValues() {
        XCTAssertEqual(ScoresheetConstants.Deductions.athleteFall, 0.15)
        XCTAssertEqual(ScoresheetConstants.Deductions.majorAthleteFall, 0.25)
        XCTAssertEqual(ScoresheetConstants.Deductions.buildingBobble, 0.25)
        XCTAssertEqual(ScoresheetConstants.Deductions.buildingFall, 0.75)
        XCTAssertEqual(ScoresheetConstants.Deductions.majorBuildingFall, 1.25)
        XCTAssertEqual(ScoresheetConstants.Deductions.boundaryViolation, 0.05)
        XCTAssertEqual(ScoresheetConstants.Deductions.timeLimitViolation, 0.05)
    }

    func testMaximums() {
        XCTAssertEqual(ScoresheetConstants.Maximums.maxScore, 50.0)
        XCTAssertEqual(ScoresheetConstants.Maximums.buildingTotal, 22.0)
        XCTAssertEqual(ScoresheetConstants.Maximums.tumblingTotal, 20.0)
        XCTAssertEqual(ScoresheetConstants.Maximums.overallTotal, 8.0)
        XCTAssertEqual(ScoresheetConstants.Maximums.level1BuildingTotal, 18.0)
        XCTAssertEqual(ScoresheetConstants.Maximums.level1MaxScore, 46.0)
    }

    func testLevelAwareFunctions() {
        XCTAssertTrue(ScoresheetConstants.isTossAllowed(forLevel: "L2"))
        XCTAssertTrue(ScoresheetConstants.isTossAllowed(forLevel: nil))
        XCTAssertFalse(ScoresheetConstants.isTossAllowed(forLevel: "L1"))

        XCTAssertEqual(ScoresheetConstants.buildingMax(forLevel: "L1"), 18.0)
        XCTAssertEqual(ScoresheetConstants.buildingMax(forLevel: "L3"), 22.0)

        XCTAssertEqual(ScoresheetConstants.maxScore(forLevel: "L1"), 46.0)
        XCTAssertEqual(ScoresheetConstants.maxScore(forLevel: "L5"), 50.0)
    }

    // MARK: - Score Range Tests

    func testScoreRangeValidation() {
        let range = ScoreRange(min: 2.5, max: 4.5, step: 0.5)
        XCTAssertTrue(range.isValid(3.0))
        XCTAssertTrue(range.isValid(2.5))
        XCTAssertTrue(range.isValid(4.5))
        XCTAssertFalse(range.isValid(2.0))
        XCTAssertFalse(range.isValid(5.0))
    }

    func testScoresheetRangesExist() {
        XCTAssertEqual(ScoresheetConstants.stuntDifficultyRange.max, 4.5)
        XCTAssertEqual(ScoresheetConstants.standingDifficultyRange.min, 1.5)
        XCTAssertEqual(ScoresheetConstants.creativityRange.step, 0.01)
    }
}
