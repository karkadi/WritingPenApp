//
//  ContentView.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 06/11/2025.
//

import SwiftUI
internal import Combine
import SVGView

// MARK: - Main View

struct ContentView: View {
    // Timer for throttled updates on macOS
    private class AnimationTimer: ObservableObject {
        static let shared = AnimationTimer()
        let timer = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect() // 50 FPS max
    }
    enum DrawMode {
        case text
        case asset
        case file
    }
    
    @State private var startDate: Date = .now
    @State private var duration: Double = 4.0
    @State private var isAnimating = true
    @State private var manualProgress: Double = 0.0
    @State private var isDraggingProgress = false
    
    @State private var selectedFontName = "Zapfino"
    @State private var availableFonts: [String] = []
    @State private var svgPath: CGPath?
    
    let drawMode: DrawMode
    let tabChangeCounter: Int
    
    let text = "Welcome"
    let fontSize = 80.0
    let svgFileName = "cat"
    let svgAssetName = "svgAsset"
    let strokeWidth = 2.0
    let strokeColor: Color = .blue
    
    var body: some View {
        VStack(spacing: 20) {
        
            if drawMode == .text {
                fontPicker
            }
            
            TimelineView(.animation) { (timeline: TimelineViewDefaultContext) in
                let progress = calculateProgress(timelineDate: timeline.date)
                
                if drawMode == .text {
                    textCanvas(for: progress)
                } else {
                    svgCanvas(for: progress)
                }
            }
            .frame(width: 400, height: drawMode == .text ? 200 : 550)
            .onChange(of: isAnimating) { _, newValue in
                if newValue {
                    // Reset start date when animation starts
                    let elapsed = manualProgress * duration
                    startDate = Date.now.addingTimeInterval(-elapsed)
                }
            }
            
            Spacer()
        
            progressBar
            
            bottomButtons
            
        }
        .onChange(of: tabChangeCounter) { _, _ in
            restartAnimation()
        }
        .onAppear {
            Task {
                switch drawMode {
                case .text:
                    let fonts = await PlatformFont.dumpAllFonts()
                    await MainActor.run {
                        availableFonts = fonts
                    }
                case .file:
                    if let url = Bundle.main.url(forResource: svgFileName, withExtension: "svg"),
                       let path = extractAllPathFromSVGUrl(url) {
                        await MainActor.run {
                            svgPath = path
                        }
                    }
                case .asset:
                    
                    if let path = extractAllPathFromSVGAssetName(svgAssetName) {
                        await MainActor.run {
                            svgPath = path
                        }
                    }
                    
                }
            }
        }
        // Throttled progress updates for macOS
        .onReceive(AnimationTimer.shared.timer) { _ in
            updateProgressIfNeeded()
        }
    }
    
    private func svgCanvas(for progress: Double) -> some View {
        Canvas { context, size in
            if let path = svgPath,
               let penPosition = context.drawSVGPath(size: size, strokeWidth: strokeWidth,
                                                     strokeColor: strokeColor, path: path, progress: progress) {
                drawPenIfNeeded(at: penPosition, in: context, progress: progress)
            }
        }
    }
    
    private func textCanvas(for progress: Double) -> some View {
        Canvas { context, size in
            // Fallback to system font
            let uiFont = PlatformFont(name: selectedFontName, size: fontSize) ?? PlatformFont.systemFont(ofSize: fontSize)
            // Create path for text with proper error handling
            if let penPosition = context.drawWriting(text, size: size, strokeWidth: strokeWidth,
                                                     strokeColor: strokeColor, font: uiFont, progress: progress) {
                drawPenIfNeeded(at: penPosition, in: context, progress: progress)
            }
        }
    }
    
    private func drawPenIfNeeded(at position: CGPoint, in context: GraphicsContext, progress: Double) {
        // Draw pen at current position
        if progress < 1.0 {
            context.drawPen(at: position)
        }
    }
    
    private var fontPicker: some View {
        Picker("Select Font", selection: $selectedFontName) {
            ForEach(availableFonts, id: \.self) { fontName in
                Text(fontName).tag(fontName)
            }
        }
#if os(iOS)
        .pickerStyle(.wheel)
#elseif os(macOS)
        .pickerStyle(.automatic)
#endif
        .frame(height: 250)
        .onChange(of: selectedFontName) { _, _ in
            restartAnimation()
        }
    }
    
    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Progress:")
                Spacer()
                Text("\(Int(manualProgress * 100))%")
                    .monospacedDigit()
                    .foregroundColor(.secondary)
            }
            .font(.caption)
            
            Slider(value: $manualProgress, in: 0...1) { editing in
                isDraggingProgress = editing
                if editing {
                    isAnimating = false
                }
                // Don't auto-resume when slider is released - let user use play button
            }
            .accentColor(.blue)
        }
        .padding()
    }
    
    private var bottomButtons: some View {
        HStack {
            // Restart Button
            Button {
                restartAnimation()
            } label: {
                Label("Restart", systemImage: "arrow.clockwise.circle.fill")
                    .font(.title2)
                    .labelStyle(.titleAndIcon)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.15))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            // Play/Pause Button
            Button {
                if isAnimating {
                    isAnimating = false
                } else {
                    // When resuming, adjust start time to continue from current progress
                    let elapsed = manualProgress * duration
                    startDate = Date.now.addingTimeInterval(-elapsed)
                    isAnimating = true
                }
            } label: {
                Label(isAnimating ? "Pause" : "Play",
                      systemImage: isAnimating ? "pause.circle.fill" : "play.circle.fill")
                .font(.title2)
                .labelStyle(.titleAndIcon)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(isAnimating ? Color.orange.opacity(0.15) : Color.green.opacity(0.15))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .padding(.bottom, 20)
    }
    
    private func calculateProgress(timelineDate: Date) -> Double {
        if isDraggingProgress {
            return manualProgress
        } else if isAnimating {
            let elapsed = timelineDate.timeIntervalSince(startDate)
            let progress = min(elapsed / duration, 1.0)
            
            // Auto-stop when animation completes
            if progress >= 1.0 {
                Task { @MainActor in
                    isAnimating = false
                    manualProgress = 1.0
                }
            }
            
            return progress
        } else {
            return manualProgress
        }
    }
    
    private func updateProgressIfNeeded() {
        guard isAnimating && !isDraggingProgress else { return }
        
        let elapsed = Date.now.timeIntervalSince(startDate)
        let progress = min(elapsed / duration, 1.0)
        
        // Only update if significant change (throttle updates)
        if abs(progress - manualProgress) > 0.01 || progress >= 0.99 {
            manualProgress = progress
        }
        
        // Auto-stop when complete
        if progress >= 1.0 {
            isAnimating = false
            manualProgress = 1.0
        }
    }
    
    // MARK: - Restart Logic
    
    private func restartAnimation() {
        isAnimating = false
        isDraggingProgress = false
        manualProgress = 0.0
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            startDate = .now
            isAnimating = true
        }
    }
}

// MARK: - Preview

#Preview("Text Canvas") {
    ContentView(drawMode: .text, tabChangeCounter: 0)
}

#Preview("SVG asset") {
    ContentView(drawMode: .asset, tabChangeCounter: 0)
}

#Preview("SVG file") {
    ContentView(drawMode: .file, tabChangeCounter: 0)
}
