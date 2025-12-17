//
//  MultiplexerSelector.swift
//  ClaudeIsland
//
//  Manages multiplexer selection state for the settings menu
//

import Combine
import Foundation

@MainActor
class MultiplexerSelector: ObservableObject {
    static let shared = MultiplexerSelector()

    // MARK: - Published State

    @Published var isPickerExpanded: Bool = false

    // MARK: - Constants

    /// Maximum number of multiplexer options to show before scrolling
    private let maxVisibleOptions = 4

    /// Height per option row
    private let rowHeight: CGFloat = 32

    private init() {}

    // MARK: - Public API

    /// Extra height needed when picker is expanded
    var expandedPickerHeight: CGFloat {
        guard isPickerExpanded else { return 0 }
        let totalOptions = MultiplexerType.allCases.count
        let visibleOptions = min(totalOptions, maxVisibleOptions)
        return CGFloat(visibleOptions) * rowHeight + 8 // +8 for padding
    }
}
