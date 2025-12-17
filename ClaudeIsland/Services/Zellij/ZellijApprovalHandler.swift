//
//  ZellijApprovalHandler.swift
//  ClaudeIsland
//
//  Handles Claude tool approval operations via zellij
//

import Foundation
import os.log

/// Handles tool approval and rejection for Claude instances in zellij
actor ZellijApprovalHandler {
    static let shared = ZellijApprovalHandler()

    /// Logger for tool approval (nonisolated static for cross-context access)
    nonisolated static let logger = Logger(subsystem: "com.claudeisland", category: "ZellijApproval")

    private init() {}

    /// Approve a tool once (sends '1' + Enter)
    func approveOnce(target: ZellijTarget) async -> Bool {
        await sendKeys(to: target, keys: "1", pressEnter: true)
    }

    /// Approve a tool always (sends '2' + Enter)
    func approveAlways(target: ZellijTarget) async -> Bool {
        await sendKeys(to: target, keys: "2", pressEnter: true)
    }

    /// Reject a tool with optional message
    func reject(target: ZellijTarget, message: String? = nil) async -> Bool {
        // First send 'n' + Enter to reject
        guard await sendKeys(to: target, keys: "n", pressEnter: true) else {
            return false
        }

        // If there's a message, send it after a brief delay
        if let message = message, !message.isEmpty {
            try? await Task.sleep(for: .milliseconds(100))
            return await sendKeys(to: target, keys: message, pressEnter: true)
        }

        return true
    }

    /// Send a message to a zellij target
    func sendMessage(_ message: String, to target: ZellijTarget) async -> Bool {
        await sendKeys(to: target, keys: message, pressEnter: true)
    }

    // MARK: - Private Methods

    private func sendKeys(to target: ZellijTarget, keys: String, pressEnter: Bool) async -> Bool {
        guard let zellijPath = await ZellijPathFinder.shared.getZellijPath() else {
            Self.logger.error("Zellij not found")
            return false
        }

        do {
            // Send the text using write-chars action
            // zellij -s <session> action write-chars "text"
            let writeArgs = ["-s", target.session, "action", "write-chars", keys]
            Self.logger.debug("Sending text to zellij session \(target.session, privacy: .public)")
            _ = try await ProcessExecutor.shared.run(zellijPath, arguments: writeArgs)

            // Send Enter as a separate command if needed
            // Enter key is ASCII 13 (carriage return) or 10 (newline)
            if pressEnter {
                Self.logger.debug("Sending Enter key")
                let enterArgs = ["-s", target.session, "action", "write", "10"]
                _ = try await ProcessExecutor.shared.run(zellijPath, arguments: enterArgs)
            }

            return true
        } catch {
            Self.logger.error("Error sending keys to zellij: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }
}
