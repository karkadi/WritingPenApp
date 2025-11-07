//
//  Segment.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 06/11/2025.
//
import Foundation

struct Segment {
    var a: CGPoint
    var b: CGPoint
    var length: CGFloat { hypot(b.x - a.x, b.y - a.y) }
}
