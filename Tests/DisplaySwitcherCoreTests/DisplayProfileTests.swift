import CoreGraphics
import Foundation
import Testing
@testable import DisplaySwitcherCore

@Suite("Dual-origin display profiles")
struct DisplayProfileTests {
    @Test("legacy JSON without externalOrigin decodes to nil")
    func legacyJSONDecodes() throws {
        let data = """
        {"internalOrigin":{"x":-1512,"y":375}}
        """.data(using: .utf8)!
        let profile = try JSONDecoder().decode(DisplayProfile.self, from: data)
        #expect(profile.internalOrigin == CGPointCodable(x: -1512, y: 375))
        #expect(profile.externalOrigin == nil)
        #expect(profile.effectiveExternalOrigin == CGPointCodable(x: 0, y: 0))
    }

    @Test("dual-origin profile survives a JSON round-trip")
    func roundTrip() throws {
        let original = DisplayProfile(
            internalOrigin: CGPoint(x: 0, y: 0),
            externalOrigin: CGPoint(x: -560, y: -1440))
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(DisplayProfile.self, from: data)
        #expect(decoded == original)
    }

    @Test("external-only move changes the profile (regression)")
    func externalOnlyMoveIsDetected() {
        // Internal-main layout: internal pinned at (0,0), user drags external.
        let before = DisplayProfile(
            internalOrigin: CGPoint(x: 0, y: 0),
            externalOrigin: CGPoint(x: 1512, y: 0))
        let after = DisplayProfile(
            internalOrigin: CGPoint(x: 0, y: 0),
            externalOrigin: CGPoint(x: -560, y: -1440))
        #expect(before != after)
    }

    @Test("originsMatch covers internal-main and legacy external-main")
    func originsMatchCases() {
        let internalMain = DisplayProfile(
            internalOrigin: CGPoint(x: 0, y: 0),
            externalOrigin: CGPoint(x: -560, y: -1440))
        #expect(LayoutApplier.originsMatch(
            internal: CGPoint(x: 0, y: 0), external: CGPoint(x: -560, y: -1440),
            profile: internalMain))
        #expect(!LayoutApplier.originsMatch(
            internal: CGPoint(x: 0, y: 0), external: CGPoint(x: 1512, y: 0),
            profile: internalMain))

        // Legacy entry (no externalOrigin) still means external at (0,0).
        let legacy = DisplayProfile(internalOrigin: CGPoint(x: -1512, y: 375))
        #expect(LayoutApplier.originsMatch(
            internal: CGPoint(x: -1512, y: 375), external: CGPoint(x: 0, y: 0),
            profile: legacy))
        #expect(!LayoutApplier.originsMatch(
            internal: CGPoint(x: -1512, y: 375), external: CGPoint(x: 1512, y: 0),
            profile: legacy))
    }

    @Test("setups survive a JSON round-trip with mixed legacy and dual entries")
    func mixedSetupsRoundTrip() throws {
        let setups: [String: DisplayProfile] = [
            "32/0.2.0": DisplayProfile(internalOrigin: CGPoint(x: -1512, y: 458)),
            "0/0.0.0": DisplayProfile(
                internalOrigin: CGPoint(x: 0, y: 0),
                externalOrigin: CGPoint(x: -560, y: -1440)),
        ]
        let data = try JSONEncoder().encode(setups)
        let decoded = try JSONDecoder().decode([String: DisplayProfile].self, from: data)
        #expect(decoded == setups)
    }
}
