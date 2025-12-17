//
//  ZellijController.swift
//  ClaudeIsland
//
//  High-level zellij operations controller
//

import Foundation

/// Controller for zellij operations
actor ZellijController {
    static let shared = ZellijController()

    private init() {}

    func findZellijTarget(forClaudePid pid: Int) async -> ZellijTarget? {
        await ZellijTargetFinder.shared.findTarget(forClaudePid: pid)
    }

    func findZellijTarget(forWorkingDirectory dir: String) async -> ZellijTarget? {
        await ZellijTargetFinder.shared.findTarget(forWorkingDirectory: dir)
    }

    func sendMessage(_ message: String, to target: ZellijTarget) async -> Bool {
        await ZellijApprovalHandler.shared.sendMessage(message, to: target)
    }

    func approveOnce(target: ZellijTarget) async -> Bool {
        await ZellijApprovalHandler.shared.approveOnce(target: target)
    }

    func approveAlways(target: ZellijTarget) async -> Bool {
        await ZellijApprovalHandler.shared.approveAlways(target: target)
    }

    func reject(target: ZellijTarget, message: String? = nil) async -> Bool {
        await ZellijApprovalHandler.shared.reject(target: target, message: message)
    }

    func switchToPane(target: ZellijTarget) async -> Bool {
        guard let zellijPath = await ZellijPathFinder.shared.getZellijPath() else {
            return false
        }

        do {
            // Focus the zellij session
            // zellij attach <session> brings the session to focus
            // However, this requires terminal interaction, so we can't fully automate it
            // Instead, we just verify the session exists
            _ = try await ProcessExecutor.shared.run(zellijPath, arguments: [
                "list-sessions", "-n"
            ])
            return true
        } catch {
            return false
        }
    }
}
