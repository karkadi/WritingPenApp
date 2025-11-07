//
//  MainTabView.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 06/11/2025.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var tabChangeCounter = 0
    var body: some View {
        TabView(selection: $selectedTab) {
            // First Tab - Pen Writing Text
            ContentView(drawMode: .asset, tabChangeCounter: tabChangeCounter)
                .tabItem {
                    Label("Drawing Asset", systemImage: "square.and.pencil")
                }
                .tag(0)
            
            // Second Tab - SVG Drawing Asset
            ContentView(drawMode: .file, tabChangeCounter: tabChangeCounter)
                .tabItem {
                    Label("Drawing File", systemImage: "square.and.pencil")
                }
                .tag(1)
            
            // Third Tab - SVG Drawing File
            ContentView(drawMode: .text, tabChangeCounter: tabChangeCounter)
                .tabItem {
                    Label("Text Writing", systemImage: "pencil.and.scribble")
                }
                .tag(2)
        }
        .onChange(of: selectedTab) { _, _ in
            tabChangeCounter += 1
        }
    }
}

#Preview {
    MainTabView()
}
