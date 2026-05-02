import Foundation
import CoreGraphics

/// Universal constants for a standard cheerleading floor.
public enum CourtConstants {
    /// Standard court width in feet (9 panels @ 8ft).
    public static let width: CGFloat = 72
    /// Standard court height in feet (7 panels @ 8ft).
    public static let height: CGFloat = 56
    /// Minimum safe distance between athletes in feet.
    public static let collisionDistance: CGFloat = 1.5
    /// Squared hit radius for selection optimization.
    public static let hitRadiusSquared: CGFloat = 9.0
}

/// Roles that an athlete can fulfill within a routine or stunt group.
public enum AthleteRole: String, Codable, CaseIterable, Hashable {
    case base
    case flyer
    case spotter
    case backspot
    case tumbler
    case stuntGroup

    public var shortLabel: String {
        switch self {
        case .base: return "B"
        case .flyer: return "F"
        case .spotter: return "S"
        case .backspot: return "BS"
        case .tumbler: return "T"
        case .stuntGroup: return "SG"
        }
    }

    public var displayName: String {
        switch self {
        case .base: return "Base"
        case .flyer: return "Flyer"
        case .spotter: return "Spotter"
        case .backspot: return "Backspot"
        case .tumbler: return "Tumbler"
        case .stuntGroup: return "Stunt Group"
        }
    }
}
