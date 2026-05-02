import Foundation

/// Utilities for calculating athlete movement paths and collision detection.
public enum PathCalculations {
    public static func distance(from: CGPoint, to: CGPoint) -> CGFloat {
        hypot(to.x - from.x, to.y - from.y)
    }

    public static func squaredDistance(from: CGPoint, to: CGPoint) -> CGFloat {
        let dx = to.x - from.x
        let dy = to.y - from.y
        return dx * dx + dy * dy
    }

    public static func quadraticBezierPoint(
        from p0: CGPoint,
        control c: CGPoint,
        to p2: CGPoint,
        t: CGFloat
    ) -> CGPoint {
        let u = 1.0 - t
        let uu = u * u
        let ut2 = 2.0 * u * t
        let tt = t * t
        return CGPoint(
            x: uu * p0.x + ut2 * c.x + tt * p2.x,
            y: uu * p0.y + ut2 * c.y + tt * p2.y
        )
    }

    public static func cubicBezierPoint(
        p0: CGPoint,
        c1: CGPoint,
        c2: CGPoint,
        p3: CGPoint,
        t: CGFloat
    ) -> CGPoint {
        let u = 1.0 - t
        let uu = u * u
        let uuu = uu * u
        let tt = t * t
        let ttt = tt * t
        return CGPoint(
            x: uuu * p0.x + 3 * uu * t * c1.x + 3 * u * tt * c2.x + ttt * p3.x,
            y: uuu * p0.y + 3 * uu * t * c1.y + 3 * u * tt * c2.y + ttt * p3.y
        )
    }

    public static func catmullRomControlPoints(
        prev: CGPoint, p0: CGPoint, p1: CGPoint, next: CGPoint
    ) -> (c1: CGPoint, c2: CGPoint) {
        let c1 = CGPoint(
            x: p0.x + (p1.x - prev.x) / 6.0,
            y: p0.y + (p1.y - prev.y) / 6.0
        )
        let c2 = CGPoint(
            x: p1.x - (next.x - p0.x) / 6.0,
            y: p1.y - (next.y - p0.y) / 6.0
        )
        return (c1, c2)
    }

    public static func waypointNodes(from start: CGPoint, to end: CGPoint, waypoints: [PathWaypoint]) -> [CGPoint] {
        [start] + waypoints.map(\.position) + [end]
    }

    public static func segmentLengths(_ nodes: [CGPoint]) -> [CGFloat] {
        guard nodes.count > 1 else { return [] }
        return (0..<(nodes.count - 1)).map { distance(from: nodes[$0], to: nodes[$0 + 1]) }
    }

    public static func athletePath(
        from: CGPoint,
        to: CGPoint,
        control: CGPoint? = nil,
        steps: Int = 10
    ) -> [CGPoint] {
        guard steps > 1 else { return [from, to] }

        var path: [CGPoint] = [from]
        for index in 1..<steps {
            let t = CGFloat(index) / CGFloat(steps - 1)
            if let control {
                path.append(quadraticBezierPoint(from: from, control: control, to: to, t: t))
            } else {
                path.append(
                    CGPoint(
                        x: from.x + (to.x - from.x) * t,
                        y: from.y + (to.y - from.y) * t
                    )
                )
            }
        }
        path.append(to)
        return path
    }

    public static func waypointPath(
        from start: CGPoint,
        to end: CGPoint,
        waypoints: [PathWaypoint],
        steps: Int = 20
    ) -> [CGPoint] {
        guard !waypoints.isEmpty else {
            return athletePath(from: start, to: end, steps: steps)
        }

        let nodes = waypointNodes(from: start, to: end, waypoints: waypoints)
        let lengths = segmentLengths(nodes)
        let totalLength = lengths.reduce(0, +)
        guard totalLength > 0 else { return [start, end] }

        var path: [CGPoint] = [start]
        for segmentIndex in 0..<(nodes.count - 1) {
            let segmentSteps = max(2, Int(round(CGFloat(steps) * lengths[segmentIndex] / totalLength)))
            let p0 = nodes[segmentIndex]
            let p1 = nodes[segmentIndex + 1]
            let waypointAtEnd = segmentIndex < waypoints.count ? waypoints[segmentIndex] : nil

            if waypointAtEnd?.isSmooth == true {
                let prev = segmentIndex > 0 ? nodes[segmentIndex - 1] : p0
                let next = segmentIndex + 2 < nodes.count ? nodes[segmentIndex + 2] : p1
                let (c1, c2) = catmullRomControlPoints(prev: prev, p0: p0, p1: p1, next: next)
                for step in 1...segmentSteps {
                    let t = CGFloat(step) / CGFloat(segmentSteps)
                    path.append(cubicBezierPoint(p0: p0, c1: c1, c2: c2, p3: p1, t: t))
                }
            } else {
                for step in 1...segmentSteps {
                    let t = CGFloat(step) / CGFloat(segmentSteps)
                    path.append(
                        CGPoint(
                            x: p0.x + (p1.x - p0.x) * t,
                            y: p0.y + (p1.y - p0.y) * t
                        )
                    )
                }
            }
        }
        return path
    }

    public static func interpolateWaypointPath(
        from start: CGPoint,
        to end: CGPoint,
        waypoints: [PathWaypoint],
        progress: CGFloat
    ) -> CGPoint {
        guard !waypoints.isEmpty else {
            return CGPoint(
                x: start.x + (end.x - start.x) * progress,
                y: start.y + (end.y - start.y) * progress
            )
        }

        let nodes = waypointNodes(from: start, to: end, waypoints: waypoints)
        let lengths = segmentLengths(nodes)
        let totalLength = lengths.reduce(0, +)
        
        guard totalLength > 0 else { return start }
        
        let targetDistance = progress * totalLength
        var accumulatedDistance: CGFloat = 0
        
        for segmentIndex in 0..<(nodes.count - 1) {
            let segmentLength = lengths[segmentIndex]
            if accumulatedDistance + segmentLength >= targetDistance || segmentIndex == nodes.count - 2 {
                let segmentProgress = (targetDistance - accumulatedDistance) / (segmentLength == 0 ? 1 : segmentLength)
                let p0 = nodes[segmentIndex]
                let p1 = nodes[segmentIndex + 1]
                let waypointAtEnd = segmentIndex < waypoints.count ? waypoints[segmentIndex] : nil
                
                if waypointAtEnd?.isSmooth == true {
                    let prev = segmentIndex > 0 ? nodes[segmentIndex - 1] : p0
                    let next = segmentIndex + 2 < nodes.count ? nodes[segmentIndex + 2] : p1
                    let (c1, c2) = catmullRomControlPoints(prev: prev, p0: p0, p1: p1, next: next)
                    return cubicBezierPoint(p0: p0, c1: c1, c2: c2, p3: p1, t: segmentProgress)
                } else {
                    return CGPoint(
                        x: p0.x + (p1.x - p0.x) * segmentProgress,
                        y: p0.y + (p1.y - p0.y) * segmentProgress
                    )
                }
            }
            accumulatedDistance += segmentLength
        }
        
        return end
    }
}
