import Foundation
import CoreGraphics

/// A single point on a transition path, supporting both straight segments and smooth curves.
public struct PathWaypoint: Codable, Identifiable, Equatable, Hashable {
    public let id: UUID
    public var position: CGPoint
    public var isSmooth: Bool
    public var holdDuration: CGFloat

    public var holdCounts: CGFloat {
        get { holdDuration }
        set { holdDuration = newValue }
    }

    public init(
        id: UUID = UUID(),
        position: CGPoint,
        isSmooth: Bool = true,
        holdDuration: CGFloat = 0
    ) {
        self.id = id
        self.position = position
        self.isSmooth = isSmooth
        self.holdDuration = holdDuration
    }

    public enum CodingKeys: String, CodingKey {
        case id, isSmooth, holdDuration
        case positionX, positionY
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(isSmooth, forKey: .isSmooth)
        try container.encode(holdDuration, forKey: .holdDuration)
        try container.encode(position.x, forKey: .positionX)
        try container.encode(position.y, forKey: .positionY)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        isSmooth = (try? container.decode(Bool.self, forKey: .isSmooth)) ?? true
        holdDuration = (try? container.decode(CGFloat.self, forKey: .holdDuration)) ?? 0
        let x = try container.decode(CGFloat.self, forKey: .positionX)
        let y = try container.decode(CGFloat.self, forKey: .positionY)
        position = CGPoint(x: x, y: y)
    }
}
