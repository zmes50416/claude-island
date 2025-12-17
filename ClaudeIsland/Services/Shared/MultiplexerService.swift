//
//  MultiplexerService.swift
//  ClaudeIsland
//
//  Unified service for terminal multiplexer operations
//  Routes to appropriate implementation (tmux or zellij) based on session's multiplexer type
//

import Foundation
import os.log

/// Unified service for terminal multiplexer operations
actor MultiplexerService {
    static let shared = MultiplexerService()

    nonisolated static let logger = Logger(subsystem: "com.claudeisland", category: "Multiplexer")

    private init() {}

    // MARK: - Target Finding

    /// Find the multiplexer target for a given Claude PID
    /// Returns the appropriate target type based on the detected multiplexer
    func findTarget(forClaudePid pid: Int, multiplexerType: MultiplexerType?) async -> Any? {
        // Use detected multiplexer type, or try both
        if let type = multiplexerType {
            return await findTarget(forClaudePid: pid, preferredType: type)
        }

        // Try tmux first (more common)
        if let target = await TmuxController.shared.findTmuxTarget(forClaudePid: pid) {
            return target
        }

        // Fall back to zellij
        if let target = await ZellijController.shared.findZellijTarget(forClaudePid: pid) {
            return target
        }

        return nil
    }

    private func findTarget(forClaudePid pid: Int, preferredType: MultiplexerType) async -> Any? {
        switch preferredType {
        case .tmux:
            return await TmuxController.shared.findTmuxTarget(forClaudePid: pid)
        case .zellij:
            return await ZellijController.shared.findZellijTarget(forClaudePid: pid)
        }
    }

    // MARK: - Approval Operations

    /// Approve a tool once
    func approveOnce(forPid pid: Int, multiplexerType: MultiplexerType?) async -> Bool {
        guard let target = await findTarget(forClaudePid: pid, multiplexerType: multiplexerType) else {
            Self.logger.warning("No multiplexer target found for PID \(pid)")
            return false
        }

        if let tmuxTarget = target as? TmuxTarget {
            return await TmuxController.shared.approveOnce(target: tmuxTarget)
        } else if let zellijTarget = target as? ZellijTarget {
            return await ZellijController.shared.approveOnce(target: zellijTarget)
        }

        return false
    }

    /// Approve a tool always
    func approveAlways(forPid pid: Int, multiplexerType: MultiplexerType?) async -> Bool {
        guard let target = await findTarget(forClaudePid: pid, multiplexerType: multiplexerType) else {
            Self.logger.warning("No multiplexer target found for PID \(pid)")
            return false
        }

        if let tmuxTarget = target as? TmuxTarget {
            return await TmuxController.shared.approveAlways(target: tmuxTarget)
        } else if let zellijTarget = target as? ZellijTarget {
            return await ZellijController.shared.approveAlways(target: zellijTarget)
        }

        return false
    }

    /// Reject a tool with optional message
    func reject(forPid pid: Int, multiplexerType: MultiplexerType?, message: String? = nil) async -> Bool {
        guard let target = await findTarget(forClaudePid: pid, multiplexerType: multiplexerType) else {
            Self.logger.warning("No multiplexer target found for PID \(pid)")
            return false
        }

        if let tmuxTarget = target as? TmuxTarget {
            return await TmuxController.shared.reject(target: tmuxTarget, message: message)
        } else if let zellijTarget = target as? ZellijTarget {
            return await ZellijController.shared.reject(target: zellijTarget, message: message)
        }

        return false
    }

    /// Send a message to the terminal
    func sendMessage(_ message: String, forPid pid: Int, multiplexerType: MultiplexerType?) async -> Bool {
        guard let target = await findTarget(forClaudePid: pid, multiplexerType: multiplexerType) else {
            Self.logger.warning("No multiplexer target found for PID \(pid)")
            return false
        }

        if let tmuxTarget = target as? TmuxTarget {
            return await TmuxController.shared.sendMessage(message, to: tmuxTarget)
        } else if let zellijTarget = target as? ZellijTarget {
            return await ZellijController.shared.sendMessage(message, to: zellijTarget)
        }

        return false
    }

    /// Switch to the pane containing the Claude session
    func switchToPane(forPid pid: Int, multiplexerType: MultiplexerType?) async -> Bool {
        guard let target = await findTarget(forClaudePid: pid, multiplexerType: multiplexerType) else {
            Self.logger.warning("No multiplexer target found for PID \(pid)")
            return false
        }

        if let tmuxTarget = target as? TmuxTarget {
            return await TmuxController.shared.switchToPane(target: tmuxTarget)
        } else if let zellijTarget = target as? ZellijTarget {
            return await ZellijController.shared.switchToPane(target: zellijTarget)
        }

        return false
    }

    // MARK: - Availability Checks

    /// Check if any multiplexer is available
    func isAnyMultiplexerAvailable() async -> Bool {
        let tmuxAvailable = await TmuxPathFinder.shared.isTmuxAvailable()
        let zellijAvailable = await ZellijPathFinder.shared.isZellijAvailable()
        return tmuxAvailable || zellijAvailable
    }

    /// Check if a specific multiplexer is available
    func isMultiplexerAvailable(_ type: MultiplexerType) async -> Bool {
        switch type {
        case .tmux:
            return await TmuxPathFinder.shared.isTmuxAvailable()
        case .zellij:
            return await ZellijPathFinder.shared.isZellijAvailable()
        }
    }
}
