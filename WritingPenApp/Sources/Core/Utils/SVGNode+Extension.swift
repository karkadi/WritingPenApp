//
//  SVGNode+Extension.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 07/11/2025.
//

import SVGView
import CoreGraphics
#if os(iOS)
internal import UIKit
#elseif os(macOS)
import AppKit
#endif

#if os(macOS)
extension NSBezierPath {
    var cgPath: CGPath {
        let path = CGMutablePath()
        let points = UnsafeMutablePointer<NSPoint>.allocate(capacity: 3)
        for i in 0..<elementCount {
            let type = element(at: i, associatedPoints: points)
            switch type {
            case .moveTo:
                path.move(to: points[0])
            case .lineTo:
                path.addLine(to: points[0])
            case .curveTo:
                path.addCurve(to: points[2], control1: points[0], control2: points[1])
            case .closePath:
                path.closeSubpath()
            case .cubicCurveTo:
                path.addCurve(to: points[2], control1: points[0], control2: points[1])
            case .quadraticCurveTo:
                path.addQuadCurve(to: points[1], control: points[0])
            @unknown default:
                break
            }
        }
        points.deallocate()
        return path
    }
}
#endif

extension SVGNode {
    func convertSVGNodeToCGPath() -> CGPath? {
        let combinedPath = CGMutablePath()
        self.traverseSVGNode(combinedPath: combinedPath, currentTransform: CGAffineTransform.identity)
        return combinedPath.isEmpty ? nil : combinedPath
    }
    
    private func traverseSVGNode(combinedPath: CGMutablePath, currentTransform: CGAffineTransform) {
        switch self {
            
        case let group as SVGGroup:
            var transform = currentTransform
            transform = transform.concatenating(group.transform)
            // Recursively process all children
            for child in group.contents {
                child.traverseSVGNode(combinedPath: combinedPath, currentTransform: transform)
            }
            
        case let path as SVGPath:
            // Convert SVG path to CGPath
            let cgPath = path.toBezierPath().cgPath
            var transform = currentTransform
            let transformedPath = cgPath.copy(using: &transform) ?? cgPath
            combinedPath.addPath(transformedPath)
            
        case let rect as SVGRect:
            // Convert rectangle to CGPath
            let cgRect = CGRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
            var path = CGPath(rect: cgRect, transform: nil)
            var transform = currentTransform
            transform = transform.concatenating(rect.transform)
            path = path.copy(using: &transform) ?? path
            combinedPath.addPath(path)
            
        case let circle as SVGCircle:
            // Convert circle to CGPath
            let center = CGPoint(x: circle.cx, y: circle.cy)
            let radius = circle.r
            let cgRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            var path = CGPath(ellipseIn: cgRect, transform: nil)
            var transform = currentTransform
            transform = transform.concatenating(circle.transform)
            path = path.copy(using: &transform) ?? path
            combinedPath.addPath(path)
            
        case let ellipse as SVGEllipse:
            // Convert ellipse to CGPath
            let center = CGPoint(x: ellipse.cx, y: ellipse.cy)
            let cgRect = CGRect(x: center.x - ellipse.rx, y: center.y - ellipse.ry,
                                width: ellipse.rx * 2, height: ellipse.ry * 2)
            var path = CGPath(ellipseIn: cgRect, transform: nil)
            var transform = currentTransform
            transform = transform.concatenating(ellipse.transform)
            path = path.copy(using: &transform) ?? path
            combinedPath.addPath(path)
            
        case let line as SVGLine:
            // Convert line to CGPath
            let path = CGMutablePath()
            path.move(to: CGPoint(x: line.x1, y: line.y1))
            path.addLine(to: CGPoint(x: line.x2, y: line.y2))
            var transform = currentTransform
            transform = transform.concatenating(line.transform)
            let finalPath = path.copy(using: &transform) ?? path
            combinedPath.addPath(finalPath)
            
        case let polyline as SVGPolyline:
            // Convert polyline to CGPath
            let path = CGMutablePath()
            if let firstPoint = polyline.points.first {
                path.move(to: CGPoint(x: firstPoint.x, y: firstPoint.y))
                for point in polyline.points.dropFirst() {
                    path.addLine(to: CGPoint(x: point.x, y: point.y))
                }
            }
            var transform = currentTransform
            transform = transform.concatenating(polyline.transform)
            let finalPath = path.copy(using: &transform) ?? path
            combinedPath.addPath(finalPath)
            
        case let polygon as SVGPolygon:
            // Convert polygon to CGPath
            let path = CGMutablePath()
            if let firstPoint = polygon.points.first {
                path.move(to: CGPoint(x: firstPoint.x, y: firstPoint.y))
                for point in polygon.points.dropFirst() {
                    path.addLine(to: CGPoint(x: point.x, y: point.y))
                }
                path.closeSubpath()
            }
            
            var transform = currentTransform
            transform = transform.concatenating(polygon.transform)
            let finalPath = path.copy(using: &transform) ?? path
            combinedPath.addPath(finalPath)
            
        default:
            // Handle other node types or ignore
            break
        }
    }
}
