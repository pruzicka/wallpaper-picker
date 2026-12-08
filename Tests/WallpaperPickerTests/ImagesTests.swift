import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import WallpaperPicker

@Suite struct ImagesTests {
    @Test func pixelBudget() {
        #expect(Analyzer.withinBudget(width: 6016, height: 3384))      // 6K
        #expect(Analyzer.withinBudget(width: 12_000, height: 12_000))  // 144 MP
        #expect(!Analyzer.withinBudget(width: 20_000, height: 20_000)) // 400 MP
        #expect(!Analyzer.withinBudget(width: 0, height: 100))
        #expect(!Analyzer.withinBudget(width: -1, height: 100))
        #expect(!Analyzer.withinBudget(width: Int.max, height: 2))     // would overflow
    }

    @Test func pixelSizeReadsAnOrdinaryPicture() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("wp-\(UUID().uuidString).png")
        defer { try? FileManager.default.removeItem(at: url) }
        let context = try #require(CGContext(data: nil, width: 8, height: 5, bitsPerComponent: 8, bytesPerRow: 0,
                                             space: CGColorSpaceCreateDeviceRGB(),
                                             bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        let image = try #require(context.makeImage())
        let dest = try #require(CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(dest, image, nil)
        #expect(CGImageDestinationFinalize(dest))
        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        #expect(Analyzer.pixelSize(source) == CGSize(width: 8, height: 5))
    }
}
