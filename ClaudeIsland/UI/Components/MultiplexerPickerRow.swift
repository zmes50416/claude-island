//
//  MultiplexerPickerRow.swift
//  ClaudeIsland
//
//  Terminal multiplexer selection picker for settings menu
//

import SwiftUI

struct MultiplexerPickerRow: View {
    @ObservedObject var multiplexerSelector: MultiplexerSelector
    @State private var isHovered = false
    @State private var selectedMultiplexer: MultiplexerType = AppSettings.multiplexer
    @State private var tmuxAvailable: Bool = false
    @State private var zellijAvailable: Bool = false

    private var isExpanded: Bool {
        multiplexerSelector.isPickerExpanded
    }

    private func setExpanded(_ value: Bool) {
        multiplexerSelector.isPickerExpanded = value
    }

    var body: some View {
        VStack(spacing: 0) {
            // Main row - shows current selection
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    setExpanded(!isExpanded)
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "rectangle.split.3x1")
                        .font(.system(size: 12))
                        .foregroundColor(textColor)
                        .frame(width: 16)

                    Text("Multiplexer")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(textColor)

                    Spacer()

                    Text(selectedMultiplexer.displayName)
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.4))
                        .lineLimit(1)

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isHovered ? Color.white.opacity(0.08) : Color.clear)
                )
            }
            .buttonStyle(.plain)
            .onHover { isHovered = $0 }

            // Expanded multiplexer list
            if isExpanded {
                VStack(spacing: 2) {
                    ForEach(MultiplexerType.allCases, id: \.self) { multiplexer in
                        MultiplexerOptionRow(
                            multiplexer: multiplexer,
                            isSelected: selectedMultiplexer == multiplexer,
                            isAvailable: isMultiplexerAvailable(multiplexer)
                        ) {
                            selectedMultiplexer = multiplexer
                            AppSettings.multiplexer = multiplexer
                        }
                    }
                }
                .padding(.leading, 28)
                .padding(.top, 4)
            }
        }
        .onAppear {
            selectedMultiplexer = AppSettings.multiplexer
            checkAvailability()
        }
    }

    private var textColor: Color {
        .white.opacity(isHovered ? 1.0 : 0.7)
    }

    private func isMultiplexerAvailable(_ multiplexer: MultiplexerType) -> Bool {
        switch multiplexer {
        case .tmux:
            return tmuxAvailable
        case .zellij:
            return zellijAvailable
        }
    }

    private func checkAvailability() {
        Task {
            tmuxAvailable = await TmuxPathFinder.shared.isTmuxAvailable()
            zellijAvailable = await ZellijPathFinder.shared.isZellijAvailable()
        }
    }
}

// MARK: - Multiplexer Option Row

private struct MultiplexerOptionRow: View {
    let multiplexer: MultiplexerType
    let isSelected: Bool
    let isAvailable: Bool
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Circle()
                    .fill(isSelected ? TerminalColors.green : Color.white.opacity(0.2))
                    .frame(width: 6, height: 6)

                Text(multiplexer.displayName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(textColor)

                if !isAvailable {
                    Text("(not installed)")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.3))
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(TerminalColors.green)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isHovered ? Color.white.opacity(0.06) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .disabled(!isAvailable)
    }

    private var textColor: Color {
        if !isAvailable {
            return .white.opacity(0.3)
        }
        return .white.opacity(isHovered ? 1.0 : 0.7)
    }
}
