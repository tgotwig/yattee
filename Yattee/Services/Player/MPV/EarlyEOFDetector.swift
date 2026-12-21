//
//  EarlyEOFDetector.swift
//  Yattee
//
//  Tells the real end of a video from an EOF that came too early.
//

import Foundation

/// Tells the real end of a video from an EOF that came too early.
///
/// Stream URLs expire after some hours. When a video resumes after a long pause,
/// mpv plays what it has buffered, fails to load more and reports EOF. Treating
/// that EOF as the end marks the video as watched and skips to the next queue
/// item, so an early EOF should refresh the stream instead.
struct EarlyEOFDetector: Sendable {
    /// An EOF within this many seconds of the duration counts as the real end.
    static let tolerance: TimeInterval = 10

    /// Position of the last early EOF that asked for a stream refresh.
    private(set) var lastEarlyEOFPosition: TimeInterval?

    /// Returns true when the EOF at `position` should refresh the stream instead of
    /// finishing the video.
    ///
    /// A second early EOF near the same position means the stream really ends there
    /// (for example a duration that is reported too long), so it returns false then
    /// instead of refreshing forever.
    mutating func shouldRefresh(position: TimeInterval, duration: TimeInterval, isLive: Bool) -> Bool {
        if canRefresh(position: position, duration: duration, isLive: isLive) {
            lastEarlyEOFPosition = position
            return true
        }

        lastEarlyEOFPosition = nil
        return false
    }

    /// Returns whether an EOF at `position` would refresh the stream, without
    /// changing any state.
    func canRefresh(position: TimeInterval, duration: TimeInterval, isLive: Bool) -> Bool {
        let isEarly = !isLive && duration > 0 && position < duration - Self.tolerance
        let repeatsLastEarlyEOF = lastEarlyEOFPosition.map { abs($0 - position) < Self.tolerance } ?? false
        return isEarly && !repeatsLastEarlyEOF
    }

    /// Forgets the last early EOF, for example when another video is loaded.
    mutating func reset() {
        lastEarlyEOFPosition = nil
    }
}
