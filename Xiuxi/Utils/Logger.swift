import os

struct Logger {
    private static let logger = os.Logger(subsystem: "com.chenchen.Xiuxi", category: "FocusApp")

    static func log(_ message: String) {
        logger.info("\(message)")
    }

    static func stateTransition(_ from: String, _ to: String) {
        logger.info("State transition: \(from) → \(to)")
    }

    static func userAction(_ action: String) {
        logger.info("User action: \(action)")
    }

    static func systemEvent(_ event: String) {
        logger.info("System event: \(event)")
    }

    static func uiEvent(_ event: String) {
        logger.info("UI event: \(event)")
    }
}
