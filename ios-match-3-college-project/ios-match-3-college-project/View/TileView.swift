//
//  TileView.swift
//  ios-match-3-college-project
//
//  View — pojedynczy kafelek na planszy.
//

import SwiftUI

struct TileView: View {
    let tile: Tile
    let isSelected: Bool
    let isHighlighted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(tileBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(tileBorder, lineWidth: (isSelected || isHighlighted) ? 3 : 1)
                    }
                    .shadow(color: .black.opacity(0.18), radius: 8, y: 4)

                Text(tile.emoji)
                    .font(.system(size: 30))
            }
            .frame(width: BoardLayout.tileSize, height: BoardLayout.tileSize)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Kolory kafelka zależne od stanu

    /// Podświetlony = czerwone tło (zaraz zniknie), zaznaczony = żółte, normalny = szare.
    private var tileBackground: Color {
        if isHighlighted { return Color.red.opacity(0.45) }
        if isSelected { return Color.yellow.opacity(0.35) }
        return Color.white.opacity(0.14)
    }

    private var tileBorder: Color {
        if isHighlighted { return Color.red }
        if isSelected { return Color.yellow }
        return Color.white.opacity(0.20)
    }
}
