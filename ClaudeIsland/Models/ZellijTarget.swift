//
//  ZellijTarget.swift
//  ClaudeIsland
//
//  Data model for zellij session/tab/pane targeting
//

import Foundation

/// Represents a zellij target (session with optional tab and pane)
struct ZellijTarget: Sendable {
    let session: String
    let tabIndex: Int?
    let paneId: Int?

    /// The session socket path used for zellij CLI commands
    nonisolated var socketPath: String? {
        // Zellij stores sockets in the runtime directory
        let runtimeDir = ProcessInfo.processInfo.environment["XDG_RUNTIME_DIR"]
            ?? "/tmp"
        let zellijDir = "\(runtimeDir)/zellij"

        // Socket files are named after the session
        let socketFile = "\(zellijDir)/\(session)"
        if FileManager.default.fileExists(atPath: socketFile) {
            return socketFile
        }

        // Also check common patterns
        let altSocket = "\(zellijDir)/\(session)/\(session)"
        if FileManager.default.fileExists(atPath: altSocket) {
            return altSocket
        }

        return nil
    }

    nonisolated init(session: String, tabIndex: Int? = nil, paneId: Int? = nil) {
        self.session = session
        self.tabIndex = tabIndex
        self.paneId = paneId
    }

    /// Parse from zellij session listing output
    /// Format: "session_name [Created ... ago]"
    nonisolated static func parseSessionName(from line: String) -> String? {
        // Remove bracketed info like "[Created 2h ago]"
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if let bracketStart = trimmed.firstIndex(of: "[") {
            return String(trimmed[..<bracketStart]).trimmingCharacters(in: .whitespaces)
        }
        return trimmed.isEmpty ? nil : trimmed
    }
}

/// Protocol for unified multiplexer target handling
protocol MultiplexerTarget: Sendable {
    var multiplexerType: MultiplexerType { get }
}

extension TmuxTarget: MultiplexerTarget {
    var multiplexerType: MultiplexerType { .tmux }
}

extension ZellijTarget: MultiplexerTarget {
    var multiplexerType: MultiplexerType { .zellij }
}
