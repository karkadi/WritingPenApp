//
//  GraphicsContext+Extension.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 07/11/2025.
//

import SwiftUI

extension GraphicsContext {
    
    func drawPen(at position: CGPoint, scale: CGFloat = 1.0) {
        let penImage = self.resolve(Image("pen"))
        
        let penSize = CGSize(width: 80, height: 80)
        let penRect = CGRect(
            x: position.x,
            y: position.y - penSize.height,
            width: penSize.width,
            height: penSize.height
        )
        self.draw(penImage, in: penRect)
    }
    
    /// Draws an SVG path onto the specified graphics context, scaling it to fit the given size, and optionally rendering only a portion of the path based on the provided progress value.
    ///
    /// - Parameters:
    ///   - context: The graphics context in which to draw the SVG path. This should be a valid drawing context such as from Core Graphics.
    ///   - size: The target size for the rendered path. The path will be scaled to fit this size while maintaining its aspect ratio.
    ///   - path: The SVG path data as a string, typically using the SVG path syntax (e.g., `"M10 10 L100 100"`).
    ///   - progress: A value between `0.0` and `1.0` indicating the proportion of the path to render.
    ///     - A value of `0.0` draws none of the path.
    ///     - A value of `1.0` draws the entire path.
    ///     - Values in between draw a partial path up to the corresponding fraction of its total length.
    ///
    /// - Important: The function expects valid SVG path data. Invalid or unsupported path commands may result in incomplete or failed rendering.
    ///
    /// - Note: This function is useful for animating the drawing of SVG shapes or revealing them progressively based on user interaction or other events.
    ///
    /// - Throws: An error may be thrown if the SVG path cannot be parsed or rendered.
    func drawSVGPath(size: CGSize, strokeWidth: CGFloat, strokeColor: Color,
                     path: CGPath, progress: CGFloat) -> CGPoint? {
        // Add validation:
        guard size.width.isFinite, size.height.isFinite,
              progress.isFinite, progress >= 0, progress <= 1 else {
            return nil
        }
        
        // Check if the path is valid before transforming
        guard !path.isEmpty else { return nil }
        
        let bounds = path.boundingBox
        
        // Calculate scale to fit within canvas
        let scale = min(
            (size.width - 40) / bounds.width,
            (size.height - 40) / bounds.height
        )
        
        let scaledWidth = bounds.width * scale
        let scaledHeight = bounds.height * scale
        let offsetX = (size.width - scaledWidth) / 2 - bounds.minX * scale
        let offsetY = (size.height - scaledHeight) / 2 - bounds.minY * scale
        
        var transform = CGAffineTransform(scaleX: scale, y: scale)
            .translatedBy(x: offsetX / scale, y: offsetY / scale)
        
        // Ensure transform doesn't contain NaN
        guard transform.a.isFinite, transform.b.isFinite,
              transform.c.isFinite, transform.d.isFinite,
              transform.tx.isFinite, transform.ty.isFinite else {
            return nil
        }
        
        guard let scaledPath = path.copy(using: &transform) else { return nil }
        
        // Use your existing animation logic
        let swiftPath = Path(scaledPath)
        let penPos = point(from: scaledPath, atPercent: progress)
        
        // Draw the written portion
        let trimmedPath = swiftPath.trimmedPath(from: 0, to: progress)
        
        let strokeStyle = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)
        
        self.stroke(trimmedPath,
                    with: .color(strokeColor), style: strokeStyle )
        
        return penPos
    }
    
    // MARK: - Drawing Function
    /// Draws writing or text effects within a specified context.
    ///
    /// - Parameters:
    ///   - context: The graphics context in which drawing operations occur.
    ///   - size: The size of the drawing area, typically in points or pixels.
    ///   - font: The font to use for rendering the writing or text.
    ///   - progress: An animation progress value (0.0 to 1.0) indicating how much of the writing effect should be revealed or drawn.
    func drawWriting(_ text: String, size: CGSize, strokeWidth: CGFloat, strokeColor: Color,
                     font: PlatformFont, progress: CGFloat) -> CGPoint? {
        // Create the text path
        let basePath = text.cgPath(font: font)
        
        // Get the natural bounds of the path
        let naturalBounds = basePath.boundingBox
        
        // Calculate scale to fit within canvas
        let scale = min(
            (size.width - 40) / naturalBounds.width,
            (size.height - 40) / naturalBounds.height
        )
        
        // Create transform: center the path in the canvas
        let scaledWidth = naturalBounds.width * scale
        let scaledHeight = naturalBounds.height * scale
        
        let offsetX = (size.width - scaledWidth) / 2 - naturalBounds.minX * scale
        let offsetY = (size.height - scaledHeight) / 2 - naturalBounds.minY * scale
        
        var transform = CGAffineTransform(scaleX: scale, y: scale)
            .translatedBy(x: offsetX / scale, y: offsetY / scale)
        
        guard let scaledPath = basePath.copy(using: &transform) else { return nil}
        
        // Convert to SwiftUI Path and get segments
        let swiftPath = Path(scaledPath)
        
        // Get pen position
        let penPos = point(from: scaledPath, atPercent: progress)
        
        // Draw the written portion of the path
        let trimmedPath = swiftPath.trimmedPath(from: 0, to: progress)
        
        let strokeStyle = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)
        // Draw with a nice stroke
        self.stroke(trimmedPath, with: .color(strokeColor), style: strokeStyle)
        
        return penPos
    }
    
    /// Calculates and returns the interpolated point along a given path at a specific percentage.
    ///
    /// - Parameters:
    ///   - path: The path or line from which to interpolate the point.
    ///   - percent: The percentage (from 0.0 to 1.0) indicating the normalized position along the path.
    /// - Returns: The interpolated point at the specified percentage along the path.
    /// - Note: If `percent` is less than 0.0, the start of the path is returned; if greater than 1.0, the end is returned.
    /// - Important: This method assumes the path is continuous and the percent parameter is normalized.
    private func point(from path: CGPath, atPercent t: CGFloat) -> CGPoint? {
        let segments = path.flattenedSegments()
        
        guard !segments.isEmpty else { return nil }
        let total = totalLength(of: segments)
        var remaining = max(0, min(1, t)) * total
        for seg in segments {
            if remaining <= seg.length {
                let r = remaining / seg.length
                return CGPoint(
                    x: seg.a.x + (seg.b.x - seg.a.x) * r,
                    y: seg.a.y + (seg.b.y - seg.a.y) * r
                )
            } else {
                remaining -= seg.length
            }
        }
        return segments.last?.b
    }
    
    private func totalLength(of segments: [Segment]) -> CGFloat {
        segments.reduce(0) { $0 + $1.length }
    }
}
