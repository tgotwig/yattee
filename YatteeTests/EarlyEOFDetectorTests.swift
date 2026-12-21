//
//  EarlyEOFDetectorTests.swift
//  YatteeTests
//
//  Tests for telling the real end of a video from an early EOF.
//

import Foundation
import Testing
@testable import Yattee

@Suite("EarlyEOFDetector Tests")
struct EarlyEOFDetectorTests {
    @Test("EOF well before the end asks for a stream refresh")
    func earlyEOFRefreshes() {
        var detector = EarlyEOFDetector()
        let refresh = detector.shouldRefresh(position: 300, duration: 1200, isLive: false)
        #expect(refresh)
        #expect(detector.lastEarlyEOFPosition == 300)
    }

    @Test("EOF at or near the end finishes the video")
    func eofNearEndFinishes() {
        var detector = EarlyEOFDetector()
        let refreshAtEnd = detector.shouldRefresh(position: 1200, duration: 1200, isLive: false)
        let refreshNearEnd = detector.shouldRefresh(position: 1195, duration: 1200, isLive: false)
        #expect(!refreshAtEnd)
        #expect(!refreshNearEnd)
    }

    @Test("EOF without a known duration finishes the video")
    func unknownDurationFinishes() {
        var detector = EarlyEOFDetector()
        let refresh = detector.shouldRefresh(position: 300, duration: 0, isLive: false)
        #expect(!refresh)
    }

    @Test("EOF of a live stream finishes it")
    func liveFinishes() {
        var detector = EarlyEOFDetector()
        let refresh = detector.shouldRefresh(position: 300, duration: 1200, isLive: true)
        #expect(!refresh)
    }

    @Test("A second early EOF at the same position finishes the video instead of refreshing forever")
    func repeatedEarlyEOFFinishes() {
        var detector = EarlyEOFDetector()
        let firstRefresh = detector.shouldRefresh(position: 300, duration: 1200, isLive: false)
        let secondRefresh = detector.shouldRefresh(position: 303, duration: 1200, isLive: false)
        #expect(firstRefresh)
        #expect(!secondRefresh)
        #expect(detector.lastEarlyEOFPosition == nil)
    }

    @Test("canRefresh answers like shouldRefresh without changing state")
    func canRefreshDoesNotChangeState() {
        var detector = EarlyEOFDetector()
        #expect(detector.canRefresh(position: 300, duration: 1200, isLive: false))
        #expect(detector.lastEarlyEOFPosition == nil)

        let refresh = detector.shouldRefresh(position: 300, duration: 1200, isLive: false)
        #expect(refresh)
        #expect(!detector.canRefresh(position: 305, duration: 1200, isLive: false))
        #expect(detector.lastEarlyEOFPosition == 300)
    }

    @Test("A later early EOF at another position refreshes again")
    func laterEarlyEOFRefreshesAgain() {
        var detector = EarlyEOFDetector()
        let firstRefresh = detector.shouldRefresh(position: 300, duration: 3600, isLive: false)
        let laterRefresh = detector.shouldRefresh(position: 2400, duration: 3600, isLive: false)
        #expect(firstRefresh)
        #expect(laterRefresh)
        #expect(detector.lastEarlyEOFPosition == 2400)
    }

    @Test("After reset an early EOF at the same position refreshes again")
    func resetForgetsLastEarlyEOF() {
        var detector = EarlyEOFDetector()
        let firstRefresh = detector.shouldRefresh(position: 300, duration: 1200, isLive: false)
        detector.reset()
        #expect(detector.lastEarlyEOFPosition == nil)

        let refreshAfterReset = detector.shouldRefresh(position: 302, duration: 1200, isLive: false)
        #expect(firstRefresh)
        #expect(refreshAfterReset)
    }
}
