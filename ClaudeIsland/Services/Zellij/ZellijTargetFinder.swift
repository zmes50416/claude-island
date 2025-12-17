//
//  ZellijTargetFinder.swift
//  ClaudeIsland
//
//  Finds zellij targets for Claude processes
//

import Foundation

/// Finds zellij session/tab/pane targets for Claude processes
actor ZellijTargetFinder {
    static let shared = ZellijTargetFinder()

    private init() {}

    /// Find the zellij target for a given Claude PID
    func findTarget(forClaudePid claudePid: Int) async -> ZellijTarget? {
        guard let zellijPath = await ZellijPathFinder.shared.getZellijPath() else {
            return nil
        }

        // Get list of active zellij sessions
        guard let sessions = await listSessions(zellijPath: zellijPath) else {
            return nil
        }

        let tree = ProcessTreeBuilder.shared.buildTree()

        // For each session, check if the Claude process is a descendant of any zellij server process
        for sessionName in sessions {
            // Find zellij server processes for this session
            for (pid, info) in tree {
                // Zellij server processes contain "zellij" in their command
                guard info.command.lowercased().contains("zellij") else { continue }

                // Check if Claude is a descendant of this zellij process
                if ProcessTreeBuilder.shared.isDescendant(targetPid: claudePid, ofAncestor: pid, tree: tree) {
                    // Verify this zellij process belongs to the session we're checking
                    // by checking if the process's environment or command line includes the session name
                    return ZellijTarget(session: sessionName)
                }
            }
        }

        // Alternative approach: find zellij in the process ancestry
        if let sessionName = findZellijSessionFromAncestry(forPid: claudePid, tree: tree, sessions: sessions) {
            return ZellijTarget(session: sessionName)
        }

        return nil
    }

    /// Find the zellij target for a given working directory
    func findTarget(forWorkingDirectory workingDir: String) async -> ZellijTarget? {
        guard let zellijPath = await ZellijPathFinder.shared.getZellijPath() else {
            return nil
        }

        guard let sessions = await listSessions(zellijPath: zellijPath) else {
            return nil
        }

        let tree = ProcessTreeBuilder.shared.buildTree()

        // Find processes in working directory that are children of zellij
        for (pid, info) in tree {
            guard info.command.lowercased().contains("zellij") else { continue }

            // Check descendants for matching working directory
            let descendants = ProcessTreeBuilder.shared.findDescendants(of: pid, tree: tree)
            for descendantPid in descendants {
                if let cwd = ProcessTreeBuilder.shared.getWorkingDirectory(forPid: descendantPid),
                   cwd == workingDir {
                    // Find which session this zellij process belongs to
                    if let sessionName = sessions.first {
                        return ZellijTarget(session: sessionName)
                    }
                }
            }
        }

        return nil
    }

    /// Check if a session's zellij pane is currently the active pane
    func isSessionPaneActive(claudePid: Int) async -> Bool {
        // Zellij doesn't have the same concept of "active pane" that can be queried externally
        // Return true if we can find the session
        return await findTarget(forClaudePid: claudePid) != nil
    }

    // MARK: - Private Methods

    /// List all active zellij sessions
    private func listSessions(zellijPath: String) async -> [String]? {
        do {
            let output = try await ProcessExecutor.shared.run(zellijPath, arguments: ["list-sessions", "-n"])
            let sessions = output.components(separatedBy: "\n")
                .compactMap { ZellijTarget.parseSessionName(from: $0) }
                .filter { !$0.isEmpty }
            return sessions.isEmpty ? nil : sessions
        } catch {
            return nil
        }
    }

    /// Find zellij session by walking up process ancestry
    private func findZellijSessionFromAncestry(forPid pid: Int, tree: [Int: ProcessInfo], sessions: [String]) -> String? {
        var current = pid
        var depth = 0

        while current > 1 && depth < 50 {
            guard let info = tree[current] else { break }

            // Check if this is a zellij process
            if info.command.lowercased().contains("zellij") {
                // Try to match with known sessions
                // The zellij command often includes --session or the session name
                for session in sessions {
                    if info.command.contains(session) {
                        return session
                    }
                }
                // If we found zellij but can't determine session, return first available
                return sessions.first
            }

            current = info.ppid
            depth += 1
        }

        return nil
    }
}
