import AppKit
import SnackCore

/// Reads what the Mac is doing right now.
enum Mac {
    static func signals() -> Signals {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: Date())
        return Signals(idle: idleSeconds(), hour: Double(parts.hour ?? 10) + Double(parts.minute ?? 0) / 60)
    }

    /// Seconds since the last key press, click or mouse move, from any app.
    static func idleSeconds() -> TimeInterval {
        CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: ~0)!)
    }
}
