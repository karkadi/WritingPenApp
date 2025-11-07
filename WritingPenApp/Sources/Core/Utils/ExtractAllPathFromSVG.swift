//
//  ExtractAllPathFromSVG.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 07/11/2025.
//

import SVGView
#if os(iOS)
internal import UIKit
#elseif os(macOS)
import AppKit
#endif

func extractAllPathFromSVGAssetName(_ name: String) -> CGPath? {
    guard let asset = NSDataAsset(name: name),
          let svgString = String(data: asset.data, encoding: .utf8),
          let svgNode = SVGParser.parse(string: svgString) else { return  nil}
    return svgNode.convertSVGNodeToCGPath()
}

func extractAllPathFromSVGUrl(_ url: URL) -> CGPath? {
    guard let svgNode = SVGParser.parse(contentsOf: url) else { return  nil}
    return svgNode.convertSVGNodeToCGPath()
}
