//
//  PlatformFont.swift
//  WritingPenApp
//
//  Created by Arkadiy KAZAZYAN on 07/11/2025.
//

#if os(iOS)
internal import UIKit
#elseif os(macOS)
import AppKit
#endif

// MARK: - Platform-Agnostic Font Type
#if os(iOS)
typealias PlatformFont = UIFont
#elseif os(macOS)
typealias PlatformFont = NSFont
#endif

extension PlatformFont {
    var ctFont: CTFont {
#if os(iOS)
        return self as CTFont
#elseif os(macOS)
        return self as CTFont
#endif
    }
    
    static func dumpAllFonts() async -> [String] {
        await Task.detached {
            var fonts: [String] = []
#if os(iOS)
            for family in UIFont.familyNames {
                //    print("Family: \(family)")
                for name in UIFont.fontNames(forFamilyName: family) {
                    //    print(" - \(name)")
                    fonts.append(name)
                }
            }
#elseif os(macOS)
            // macOS implementation
            let familyNames = NSFontManager.shared.availableFontFamilies
            for family in familyNames {
                if let members = NSFontManager.shared.availableMembers(ofFontFamily: family) {
                    for member in members {
                        // member[0] is the font name, member[1] is the weight
                        if let fontName = member[0] as? String {
                            fonts.append(fontName)
                        }
                    }
                }
                
            }
#endif
            return fonts.sorted()
        }.value
    }
}
