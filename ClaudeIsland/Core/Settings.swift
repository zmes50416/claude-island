//
//  Settings.swift
//  ClaudeIsland
//
//  App settings manager using UserDefaults
//

import Foundation

/// Available terminal multiplexers
enum MultiplexerType: String, CaseIterable {
    case tmux = "tmux"
    case zellij = "zellij"

    /// Display name for UI
    var displayName: String {
        switch self {
        case .tmux: return "tmux"
        case .zellij: return "Zellij"
        }
    }
}

/// Available notification sounds
enum NotificationSound: String, CaseIterable {
    case none = "None"
    case pop = "Pop"
    case ping = "Ping"
    case tink = "Tink"
    case glass = "Glass"
    case blow = "Blow"
    case bottle = "Bottle"
    case frog = "Frog"
    case funk = "Funk"
    case hero = "Hero"
    case morse = "Morse"
    case purr = "Purr"
    case sosumi = "Sosumi"
    case submarine = "Submarine"
    case basso = "Basso"

    /// The system sound name to use with NSSound, or nil for no sound
    var soundName: String? {
        self == .none ? nil : rawValue
    }
}

enum AppSettings {
    private static let defaults = UserDefaults.standard

    // MARK: - Keys

    private enum Keys {
        static let notificationSound = "notificationSound"
        static let multiplexer = "multiplexer"
    }

    // MARK: - Notification Sound

    /// The sound to play when Claude finishes and is ready for input
    static var notificationSound: NotificationSound {
        get {
            guard let rawValue = defaults.string(forKey: Keys.notificationSound),
                  let sound = NotificationSound(rawValue: rawValue) else {
                return .pop // Default to Pop
            }
            return sound
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.notificationSound)
        }
    }

    // MARK: - Multiplexer

    /// The preferred terminal multiplexer for session control
    static var multiplexer: MultiplexerType {
        get {
            guard let rawValue = defaults.string(forKey: Keys.multiplexer),
                  let multiplexer = MultiplexerType(rawValue: rawValue) else {
                return .tmux // Default to tmux
            }
            return multiplexer
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.multiplexer)
        }
    }
}
