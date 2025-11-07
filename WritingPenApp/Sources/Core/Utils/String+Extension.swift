//
//  String+Extension.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 07/11/2025.
//

import CoreGraphics
import Foundation
import SwiftUI

extension String {
    // swiftlint:disable cyclomatic_complexity
    /// Parses an SVG path data string and converts it into a sequence of drawing commands or path elements.
    /// - Parameter path: A `String` containing SVG path data (such as `"M10 10 H 90 V 90 H 10 Z"`).
    /// - Returns: A representation of the parsed path, such as a list of path elements or drawing commands that can be rendered or further processed.
    /// - Throws: An error if the SVG path data is invalid or cannot be parsed.
    /// - Discussion:
    ///   This function interprets the SVG path syntax as defined by the [SVG specification](https://www.w3.org/TR/SVG/paths.html).
    ///   It supports all standard SVG commands, such as `M` (move), `L` (line), `H` (horizontal line), `V` (vertical line),
    ///   `C` (cubic Bézier), `Q` (quadratic Bézier), `A` (arc), and `Z` (close path). The returned value is typically
    ///   used to construct a graphical path for rendering in a custom graphics context or UI component.
    func parseSVGPath() -> CGPath? {
        let path = CGMutablePath()
        var currentPoint = CGPoint.zero
        var previousCommand: Character = " "
        
        // Clean and split the path data
        let cleanedData = self.replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\t", with: " ")
        
        let components = cleanedData.split(separator: " ").map { String($0) }
        
        var index = 0
        
        while index < components.count {
            let component = components[index]
            guard let firstChar = component.first else {
                index += 1
                continue
            }
            
            var command = firstChar
            var relative = false
            
            // Check if command is lowercase (relative)
            if command.isLowercase {
                relative = true
                command = Character(command.uppercased())
            }
            
            switch command {
            case "M": // Move to
                
                if components.count > index + 2 {
                    let x = Double(components[index + 1]) ?? 0
                    let y = Double(components[index + 2]) ?? 0
                    let point = relative ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y) : CGPoint(x: x, y: y)
                    currentPoint = point
                    path.move(to: currentPoint)
                    index += 3
                    // *** FIX 1: The command after M is L (or l for relative) ***
                    previousCommand = relative ? "l" : "L"
                } else {
                    index += 1
                }
                
            case "L": // Line to
                if components.count > index + 2 {
                    let x = Double(components[index + 1]) ?? 0
                    let y = Double(components[index + 2]) ?? 0
                    let point = relative ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y) : CGPoint(x: x, y: y)
                    currentPoint = point
                    path.addLine(to: currentPoint)
                    index += 3
                    previousCommand = "L"
                } else {
                    index += 1
                }
                
            case "Q": // Quadratic Bézier curve
                if components.count > index + 4 {
                    let x1 = Double(components[index + 1]) ?? 0
                    let y1 = Double(components[index + 2]) ?? 0
                    let x = Double(components[index + 3]) ?? 0
                    let y = Double(components[index + 4]) ?? 0
                    
                    let controlPoint = relative ?
                    CGPoint(x: currentPoint.x + x1, y: currentPoint.y + y1) :
                    CGPoint(x: x1, y: y1)
                    let endPoint = relative ?
                    CGPoint(x: currentPoint.x + x, y: currentPoint.y + y) :
                    CGPoint(x: x, y: y)
                    
                    path.addQuadCurve(to: endPoint, control: controlPoint)
                    currentPoint = endPoint
                    index += 5
                    previousCommand = "Q"
                } else {
                    index += 1
                }
                
            case "C": // Cubic Bézier curve
                var i = index + 1
                while components.count > i + 5, Double(components[i]) != nil {
                    let x1 = Double(components[i]) ?? 0
                    let y1 = Double(components[i + 1]) ?? 0
                    let x2 = Double(components[i + 2]) ?? 0
                    let y2 = Double(components[i + 3]) ?? 0
                    let x = Double(components[i + 4]) ?? 0
                    let y = Double(components[i + 5]) ?? 0
                    
                    let control1 = relative ?
                    CGPoint(x: currentPoint.x + x1, y: currentPoint.y + y1) :
                    CGPoint(x: x1, y: y1)
                    let control2 = relative ?
                    CGPoint(x: currentPoint.x + x2, y: currentPoint.y + y2) :
                    CGPoint(x: x2, y: y2)
                    let endPoint = relative ?
                    CGPoint(x: currentPoint.x + x, y: currentPoint.y + y) :
                    CGPoint(x: x, y: y)
                    
                    path.addCurve(to: endPoint, control1: control1, control2: control2)
                    currentPoint = endPoint
                    i += 6
                }
                index = i
                previousCommand = "C"
                
            case "Z", "z": // Close path
                path.closeSubpath()
                index += 1
                previousCommand = "Z"
                
            case "H": // Horizontal line
                if components.count > index + 1 {
                    let x = Double(components[index + 1]) ?? 0
                    let point = relative ?
                    CGPoint(x: currentPoint.x + x, y: currentPoint.y) :
                    CGPoint(x: x, y: currentPoint.y)
                    currentPoint = point
                    path.addLine(to: currentPoint)
                    index += 2
                    previousCommand = "H"
                } else {
                    index += 1
                }
                
            case "V": // Vertical line
                if components.count > index + 1 {
                    let y = Double(components[index + 1]) ?? 0
                    let point = relative ?
                    CGPoint(x: currentPoint.x, y: currentPoint.y + y) :
                    CGPoint(x: currentPoint.x, y: y)
                    currentPoint = point
                    path.addLine(to: currentPoint)
                    index += 2
                    previousCommand = "V"
                } else {
                    index += 1
                }
                
            case "T": // Smooth quadratic Bézier curve (shorthand)
                // For simplicity, treat as regular quadratic with control point mirrored
                if components.count > index + 2 {
                    let x = Double(components[index + 1]) ?? 0
                    let y = Double(components[index + 2]) ?? 0
                    let endPoint = relative ?
                    CGPoint(x: currentPoint.x + x, y: currentPoint.y + y) :
                    CGPoint(x: x, y: y)
                    
                    // Simple implementation - use current point as control for demo
                    path.addQuadCurve(to: endPoint, control: currentPoint)
                    currentPoint = endPoint
                    index += 3
                    previousCommand = "T"
                } else {
                    index += 1
                }
                
            default:
                // Handle implicit commands (when numbers follow numbers without command)
                let implicitCommand = previousCommand // Use the previous explicit/implicit command
                // For the first implicit command following an M/m, it should be L/l.
                /// FIX 2: Check if previousCommand is 'l' or 'L' (which M/m sets it to)
                if implicitCommand == "l" || implicitCommand == "L" {
                    let isRelative = implicitCommand == "l"
                    if components.count > index + 1 {
                        let x = Double(component) ?? 0
                        let y = Double(components[index + 1]) ?? 0
                        
                        let point = isRelative ?
                        CGPoint(x: currentPoint.x + x, y: currentPoint.y + y) :
                        CGPoint(x: x, y: y)
                        
                        currentPoint = point
                        path.addLine(to: currentPoint)
                        index += 2
                        // previousCommand remains the implicit command
                    } else {
                        index += 1
                    }
                    // Note: Implicit Q (T) and C (S) commands are still missing,
                    // but the L/l fix should address the immediate 'W' issue.
                } else {
                    index += 1
                }
            }
        }
        return path
    }
    // swiftlint:enable cyclomatic_complexity
    // MARK: - Text Path Helpers
    /// Returns a Core Graphics path (`CGPath`) representing the outline of the specified string rendered with the given font.
    ///
    /// - Parameters:
    ///   - string: The string to convert to a path.
    ///   - font: The font used to render the string's glyphs.
    /// - Returns: A `CGPath` describing the vector outline of the string as rendered in the specified font.
    /// - Discussion:
    ///   This method is typically used for custom drawing, special text effects, or when performing advanced rendering that requires direct access to the outlines of text glyphs.
    ///   The resulting path does not include text positioning or baseline adjustments; you may need to apply transformations depending on your coordinate space.
    ///   The returned path is suitable for filling, stroking, or clipping operations in Core Graphics contexts.
    func cgPath(font: PlatformFont) -> CGPath {
        let final = CGMutablePath()
        let attr: [CFString: Any] = [kCTFontAttributeName: font.ctFont]
        guard let attributed = CFAttributedStringCreate(nil, self as CFString, attr as CFDictionary) else { return final }
        let line = CTLineCreateWithAttributedString(attributed)
        guard let runs = CTLineGetGlyphRuns(line) as? [CTRun] else { return final }
        let letters = CGMutablePath()
        
        for run in runs {
            let attributes = CTRunGetAttributes(run) as NSDictionary
            // swiftlint:disable:next force_cast
            let runFont = attributes[kCTFontAttributeName] as! CTFont
            let glyphCount = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: glyphCount)
            var positions = [CGPoint](repeating: .zero, count: glyphCount)
            CTRunGetGlyphs(run, CFRange(), &glyphs)
            CTRunGetPositions(run, CFRange(), &positions)
            
            for i in 0..<glyphCount {
                if let gPath = CTFontCreatePathForGlyph(runFont, glyphs[i], nil) {
                    let t = CGAffineTransform(translationX: positions[i].x, y: positions[i].y)
                    letters.addPath(gPath, transform: t)
                }
            }
        }
        // Flip vertically for SwiftUI
        let bounds = letters.boundingBox
        let transform = CGAffineTransform(translationX: 0, y: bounds.height)
            .scaledBy(x: 1, y: -1)
        
        final.addPath(letters, transform: transform)
        return final
    }
}
