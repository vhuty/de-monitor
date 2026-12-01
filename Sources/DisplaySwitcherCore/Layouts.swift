import CoreGraphics
import Foundation

// Origin (0,0) is the main display. Both origins are stored so
// internal-main layouts (laptop as main, external as secondary)
// round-trip faithfully; legacy entries without externalOrigin
// mean external-main at (0,0).
public struct DisplayProfile: Codable, Sendable, Equatable {
    public var internalOrigin: CGPointCodable
    public var externalOrigin: CGPointCodable?

    public init(internalOrigin: CGPoint, externalOrigin: CGPoint? = nil) {
        self.internalOrigin = CGPointCodable(internalOrigin)
        self.externalOrigin = externalOrigin.map { CGPointCodable($0) }
    }

    /// Effective external origin (legacy entries predate the field).
    public var effectiveExternalOrigin: CGPointCodable {
        externalOrigin ?? CGPointCodable(x: 0, y: 0)
    }
}

public struct CGPointCodable: Codable, Sendable, Equatable {
    public var x: Int
    public var y: Int

    public init(_ p: CGPoint) {
        self.x = Int(p.x)
        self.y = Int(p.y)
    }

    public init(x: Int, y: Int) {
        self.x = x; self.y = y
    }

    public var cgPoint: CGPoint { CGPoint(x: x, y: y) }
}
