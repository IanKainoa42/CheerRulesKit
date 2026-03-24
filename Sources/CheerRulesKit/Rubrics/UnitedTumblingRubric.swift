//
//  UnitedTumblingRubric.swift
//  CheerRulesKit
//
//  Created by Ian Richardson on 2026-03-07.
//

import Foundation

/// Defines the "United Scoring System" rubric for Tumbling and Jumps.
public struct UnitedTumblingRubric {
    // MARK: - Tumbling & Jump Quantity Chart

    public struct QuantityRow: Sendable {
        public let athleteRange: ClosedRange<Int>
        public let majority: Int
        public let most: Int
        public let max: Int

        public init(athleteRange: ClosedRange<Int>, majority: Int, most: Int, max: Int) {
            self.athleteRange = athleteRange
            self.majority = majority
            self.most = most
            self.max = max
        }
    }

    public static let quantityTable: [QuantityRow] = [
        .init(athleteRange: 5...11, majority: 5, most: 6, max: 10),
        .init(athleteRange: 12...17, majority: 6, most: 7, max: 12),
        .init(athleteRange: 18...22, majority: 9, most: 10, max: 18),
        .init(athleteRange: 23...30, majority: 11, most: 12, max: 22),
        .init(athleteRange: 31...38, majority: 15, most: 16, max: 30),
    ]

    public static func row(forAthleteCount n: Int) -> QuantityRow? {
        quantityTable.first { $0.athleteRange.contains(n) }
    }
}
