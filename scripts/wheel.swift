#!/usr/bin/env swift
// From the project root run swift scripts/wheel.swift on macOS.
// Bake the exact hue/saturation function used by source/Color.mc so the
// watch only has to draw a single bitmap as the thumb moves.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

func makeWheel(_ size: Int, _ name: String) {
    let radius = Double(size) / 2
    var bytes = Data()
    for y in 0..<size {
        for x in 0..<size {
            let dx = Double(x) + 0.5 - radius
            let dy = radius - Double(y) - 0.5
            let d = hypot(dx, dy)
            let h = (atan2(dy, dx) * 3 / .pi + 6).truncatingRemainder(dividingBy: 6)
            let saturation = min(1, d / radius)
            let alpha = min(1, max(0, radius + 0.5 - d))
            for offset in [5, 3, 1] {
                let k = (Double(offset) + h).truncatingRemainder(dividingBy: 6)
                let channel = 1 - saturation * max(0, min(k, 4 - k, 1))
                bytes.append(UInt8((channel * alpha * 255).rounded()))
            }
            bytes.append(UInt8((alpha * 255).rounded()))
        }
    }
    let image = CGImage(width: size, height: size, bitsPerComponent: 8, bitsPerPixel: 32,
        bytesPerRow: size * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
        provider: CGDataProvider(data: bytes as CFData)!, decode: nil, shouldInterpolate: true, intent: .defaultIntent)!
    let path = URL(fileURLWithPath: name)
    let file = CGImageDestinationCreateWithURL(path as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(file, image, nil)
    precondition(CGImageDestinationFinalize(file))
}

for width in [208, 218, 240, 260, 280, 320, 360, 390, 416, 448, 454, 466] {
    makeWheel(2 * Int((116.0 * Double(width) / 390).rounded()), "assets/\(width)/wheel.png")
    makeWheel(2 * Int((17.0 * Double(width) / 390).rounded()), "assets/\(width)/swatch.png")
}
