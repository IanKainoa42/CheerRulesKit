import Foundation

/// Predefined athlete arrangements for common cheer formations.
public enum FormationTemplates {
    /// Calculates a default spawn position for an athlete based on their index in the roster.
    public static func defaultSpawnPosition(for index: Int) -> CGPoint {
        let athletesPerRow = 8
        let col = index % athletesPerRow
        let row = index / athletesPerRow

        let x = min(CourtConstants.width - 2, 8.0 + CGFloat(col) * 8.0)
        let panelIndex = row / 2
        let isCenter = row % 2 == 1
        let y = min(
            CourtConstants.height - 2,
            8.0 + CGFloat(panelIndex) * 8.0 + (isCenter ? 4.0 : 0.0)
        )
        return CGPoint(x: x, y: y)
    }

    /// Returns a list of CGPoints arranged in a standard 10-person bowling pin (triangle) formation.
    public static func bowlingPinPositions() -> [CGPoint] {
        let centerX: CGFloat = CourtConstants.width / 2
        let startY: CGFloat = CourtConstants.height / 2 - 6
        let rowSpacing: CGFloat = 4
        let colSpacing: CGFloat = 4

        var positions: [CGPoint] = []
        for row in 0...3 {
            let count = row + 1
            let y = startY + CGFloat(row) * rowSpacing
            let rowWidth = CGFloat(count - 1) * colSpacing
            let startX = centerX - rowWidth / 2
            for col in 0..<count {
                positions.append(CGPoint(x: startX + CGFloat(col) * colSpacing, y: y))
            }
        }
        return positions
    }
}
