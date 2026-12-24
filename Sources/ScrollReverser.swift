import ApplicationServices

/// Reverses scroll events that come from a mouse wheel and leaves all others untouched.
final class ScrollReverser {
    /// Called on the main queue when macOS shuts the event tap down, e.g. because access was revoked.
    var onInterruption: (() -> Void)?

    private var tap: CFMachPort?
    private var source: CFRunLoopSource?

    var isRunning: Bool { tap != nil }

    /// Starts reversing. Returns `false` if Accessibility access has not been granted.
    func start() -> Bool {
        if isRunning { return true }
        guard AXIsProcessTrusted() else { return false }

        let callback: CGEventTapCallBack = { _, type, event, context in
            let reverser = Unmanaged<ScrollReverser>.fromOpaque(context!).takeUnretainedValue()
            reverser.handle(type, event)
            return Unmanaged.passUnretained(event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .tailAppendEventTap,
            options: .defaultTap,
            eventsOfInterest: 1 << CGEventType.scrollWheel.rawValue,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }

        self.tap = tap
        source = CFMachPortCreateRunLoopSource(nil, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        return true
    }

    func stop() {
        guard let tap else { return }
        CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        CFMachPortInvalidate(tap)
        self.tap = nil
        source = nil
    }

    func handle(_ type: CGEventType, _ event: CGEvent) {
        switch type {
        case .scrollWheel:
            // Wheels scroll in discrete steps. Trackpads and Magic Mouse scroll continuously.
            if event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0 {
                Self.reverse(event)
            }
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap, AXIsProcessTrusted() {
                CGEvent.tapEnable(tap: tap, enable: true)
            } else {
                DispatchQueue.main.async { [weak self] in
                    self?.stop()
                    self?.onInterruption?()
                }
            }
        default:
            break
        }
    }

    static func reverse(_ event: CGEvent) {
        let axes: [(line: CGEventField, point: CGEventField, fixed: CGEventField)] = [
            (.scrollWheelEventDeltaAxis1, .scrollWheelEventPointDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1),
            (.scrollWheelEventDeltaAxis2, .scrollWheelEventPointDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2),
        ]
        for axis in axes {
            // Setting the line delta makes macOS recompute the other two, so read everything first.
            let line = event.getIntegerValueField(axis.line)
            let point = event.getIntegerValueField(axis.point)
            let fixed = event.getDoubleValueField(axis.fixed)
            event.setIntegerValueField(axis.line, value: -line)
            event.setIntegerValueField(axis.point, value: -point)
            event.setDoubleValueField(axis.fixed, value: -fixed)
        }
    }
}
