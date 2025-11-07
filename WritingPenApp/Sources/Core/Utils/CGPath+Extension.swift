//
//  CGPath+Extension.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 07/11/2025.
//

import CoreGraphics

extension CGPath {
    /// Flattens a collection of nested segments into a single, linear sequence.
    ///
    /// This function takes a collection containing segments, which themselves may contain
    /// further nested segments, and returns a flat array that includes all segments in
    /// depth-first order. This is useful when you need to process all segments uniformly
    /// or when working with algorithms that require a non-nested structure.
    ///
    /// - Parameter segments: The root collection of segments to flatten. Each segment may
    ///   contain its own child segments, forming a tree-like structure.
    /// - Returns: An array containing all segments from the original collection and its
    ///   descendants, in depth-first traversal order.
    ///
    /// - Note: This function is typically used to simplify the traversal or manipulation
    ///   of hierarchical segment structures, such as when rendering, searching, or
    ///   serializing the data structure.
    ///
    /// - SeeAlso: `Segment`, `flattenedSegments`
    func flattenedSegments() -> [Segment] {
        var segments: [Segment] = []
        var current: CGPoint = .zero
        self.applyWithBlock { ptr in
            let e = ptr.pointee
            switch e.type {
            case .moveToPoint:
                current = e.points[0]
                
            case .addLineToPoint:
                let p = e.points[0]
                segments.append(Segment(a: current, b: p))
                current = p
                
            case .addQuadCurveToPoint:
                // Approximate quad curve with multiple line segments
                let control = e.points[0]
                let end = e.points[1]
                let steps = 10
                
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    
                    let oneMinusT = 1 - t
                    let oneMinusTSquared = oneMinusT * oneMinusT
                    let tSquared = t * t
                    let twoOneMinusTT = 2 * oneMinusT * t
                    
                    let x = oneMinusTSquared * current.x + twoOneMinusTT * control.x + tSquared * end.x
                    let y = oneMinusTSquared * current.y + twoOneMinusTT * control.y + tSquared * end.y
                    
                    let point = CGPoint(x: x, y: y)
                    segments.append(Segment(a: current, b: point))
                    current = point
                }
                
            case .addCurveToPoint:
                // Approximate cubic curve with multiple line segments
                let control1 = e.points[0]
                let control2 = e.points[1]
                let end = e.points[2]
                let steps = 10
                
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    
                    let oneMinusT = 1 - t
                    let oneMinusTSquared = oneMinusT * oneMinusT
                    let oneMinusTCubed = oneMinusTSquared * oneMinusT
                    let tSquared = t * t
                    let tCubed = tSquared * t
                    
                    let threeOneMinusTSquaredT = 3 * oneMinusTSquared * t
                    let threeOneMinusTTsquared = 3 * oneMinusT * tSquared
                    
                    let x = oneMinusTCubed * current.x +
                    threeOneMinusTSquaredT * control1.x +
                    threeOneMinusTTsquared * control2.x +
                    tCubed * end.x
                    
                    let y = oneMinusTCubed * current.y +
                    threeOneMinusTSquaredT * control1.y +
                    threeOneMinusTTsquared * control2.y +
                    tCubed * end.y
                    
                    let point = CGPoint(x: x, y: y)
                    segments.append(Segment(a: current, b: point))
                    current = point
                }
                
            default:
                break
            }
        }
        return segments
    }
    
}
