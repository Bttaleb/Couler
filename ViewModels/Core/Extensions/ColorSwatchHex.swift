//
//  ColorSwatchHex.swift
//  Atelier
//
//  Stores fabric preview colors as "#AARRGGBB" so Supabase stays a single nullable text column.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

extension Color {

    init?(swatchARGBHex hex: String) {
        let s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleaned = s.hasPrefix("#") ? String(s.dropFirst()) : s
        let scanner = Scanner(string: cleaned)
        var value: UInt64 = 0
        guard scanner.scanHexInt64(&value), cleaned.count == 6 || cleaned.count == 8 else { return nil }

        let hasAlpha = cleaned.count == 8

        let a: Double
        let r: Double
        let g: Double
        let b: Double

        if hasAlpha {
            a = Double((value & 0xFF000000) >> 24) / 255
            r = Double((value & 0x00FF0000) >> 16) / 255
            g = Double((value & 0x0000FF00) >> 8) / 255
            b = Double(value & 0x000000FF) / 255
        } else {
            a = 1
            r = Double((value & 0xFF0000) >> 16) / 255
            g = Double((value & 0x00FF00) >> 8) / 255
            b = Double(value & 0x0000FF) / 255
        }

        self.init(red: r, green: g, blue: b, opacity: a)
    }

    #if canImport(UIKit)
    /// Canonical form for Postgres: `#AARRGGBB`.
    func toARGBHexString() -> String? {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return String(
            format: "#%02X%02X%02X%02X",
            Int(round(a * 255)),
            Int(round(r * 255)),
            Int(round(g * 255)),
            Int(round(b * 255))
        )
    }
    #endif
}
