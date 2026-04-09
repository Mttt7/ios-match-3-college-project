//
//  BoardView.swift
//  ios-match-3-college-project
//
//  View — siatka 5×6 kafelków planszy.
//

import SwiftUI

struct BoardView: View {
    @ObservedObject var game: GameViewModel

    private var gridColumns: [GridItem] {
        Array(
            repeating: GridItem(.fixed(BoardLayout.tileSize), spacing: BoardLayout.gridSpacing),
            count: game.columns
        )
    }

    var body: some View {
        VStack(spacing: 14) {
            LazyVGrid(columns: gridColumns, spacing: BoardLayout.gridSpacing) {
                ForEach(Array(game.board.enumerated()), id: \.element.id) { index, tile in
                    TileView(
                        tile: tile,
                        isSelected: game.selectedIndex == index,
                        isHighlighted: game.highlightedIndexes.contains(index)
                    ) {
                        game.handleTileTap(at: index)
                    }
                }
            }
            .padding(BoardLayout.boardPadding)
            .background(Color.black.opacity(0.20))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .animation(.spring(response: 0.28, dampingFraction: 0.82), value: game.board.map(\.id))
            .animation(.easeInOut(duration: 0.18), value: game.selectedIndex)

            Text("Stuknij dwa sąsiednie pola, aby zamienić emoji.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.70))
        }
    }
}

/// Stałe layoutu planszy — wydzielone, żeby łatwo zmieniać rozmiary.
enum BoardLayout {
    static let tileSize: CGFloat = 52
    static let gridSpacing: CGFloat = 8
    static let boardPadding: CGFloat = 10
}
