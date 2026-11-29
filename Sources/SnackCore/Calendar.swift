import Foundation

/// One calendar event, as far as timing a snack goes.
public struct CalendarEvent {
    public var start: Date
    public var end: Date
    /// Other people are invited: a real meeting, not a block you put in for yourself.
    public var withPeople: Bool

    public init(start: Date, end: Date, withPeople: Bool) {
        self.start = start
        self.end = end
        self.withPeople = withPeople
    }
}

/// Which events keep a snack back, and which ones ending make a good moment for one.
public enum CalendarRule {
    /// Not now: something starts within `window`, or a meeting with people is on. A block with nobody
    /// else in it (a focus block, a reminder) only holds snacks back in the minutes before it starts.
    public static func soon(_ events: [CalendarEvent], now: Date, window: TimeInterval) -> Bool {
        events.contains { e in
            (e.start > now && e.start <= now.addingTimeInterval(window))
                || (e.withPeople && e.start <= now && e.end > now)
        }
    }

    /// Something ended within the last `window`: a natural break.
    public static func justEnded(_ events: [CalendarEvent], now: Date, window: TimeInterval) -> Bool {
        events.contains { $0.end <= now && $0.end > now.addingTimeInterval(-window) }
    }
}
