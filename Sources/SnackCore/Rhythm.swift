import Foundation

/// What the Mac looks like right now, as far as timing a snack goes.
public struct Signals {
    /// Seconds since the last key press, click or mouse move.
    public var idle: TimeInterval
    /// The time of day, in hours (13.5 is half past one).
    public var hour: Double

    public init(idle: TimeInterval, hour: Double = 10) {
        self.idle = idle
        self.hour = hour
    }
}

/// Counts time spent using the Mac and says when a snack should show.
///
/// A snack is due after `every` seconds of use and shows at the next pause in typing (no input for
/// `pauseAfter` seconds). Nothing else holds it back: Skip or +5/+15 are the way out. Stepping away for
/// `awayAfter` seconds counts as a break, so the count starts again.
///
/// Coming back from a long break around lunch brings the next snack forward, as a walk: moving soon
/// after a meal does the most good.
public struct Rhythm {
    public var every: TimeInterval
    public var awayAfter: TimeInterval
    public var pauseAfter: TimeInterval
    public var snoozeFor: TimeInterval
    /// A break at least this long, ending between `lunch` hours, counts as a meal.
    public var mealBreak: TimeInterval = 20 * 60
    public var lunch: ClosedRange<Double> = 11.5...15
    /// After a meal, how many seconds of use until the walk.
    public var afterMeal: TimeInterval = 10 * 60

    /// Seconds of use since the last snack or break.
    public private(set) var used: TimeInterval = 0
    /// The next snack follows a meal break, so it should be a walk.
    public private(set) var afterLunch = false
    /// How long the current (or last) time away has lasted.
    private var awayFor: TimeInterval = 0

    public init(
        every: TimeInterval = 30 * 60, awayAfter: TimeInterval = 5 * 60,
        pauseAfter: TimeInterval = 4, snoozeFor: TimeInterval = 10 * 60
    ) {
        self.every = every
        self.awayAfter = awayAfter
        self.pauseAfter = pauseAfter
        self.snoozeFor = snoozeFor
    }

    public var isDue: Bool { used >= every }

    /// Minutes of use left before a snack is due.
    public var minutesLeft: Int { max(0, Int(((every - used) / 60).rounded(.up))) }

    /// Moves time on by `dt` seconds. Returns true when the snack should show now.
    /// `dt` is capped at 5 s, so a Mac waking from sleep doesn't count the sleep as use.
    public mutating func tick(_ dt: TimeInterval, _ s: Signals) -> Bool {
        if s.idle >= awayAfter {
            used = 0
            awayFor = s.idle
            return false
        }
        if awayFor > 0 {
            if awayFor >= mealBreak, lunch.contains(s.hour) {
                used = every - afterMeal
                afterLunch = true
            }
            awayFor = 0
        }
        used += min(max(dt, 0), 5)
        return isDue && s.idle >= pauseAfter
    }

    /// Whether being away this long should close a snack nobody answered.
    public func wasAway(_ s: Signals) -> Bool { s.idle >= awayAfter }

    /// The snack was done (or skipped by stepping away): start counting again.
    public mutating func reset() {
        used = 0
        afterLunch = false
    }

    /// "Later": come back after `seconds` more seconds of use (default `snoozeFor`).
    public mutating func snooze(_ seconds: TimeInterval? = nil) { used = max(0, every - (seconds ?? snoozeFor)) }
}
