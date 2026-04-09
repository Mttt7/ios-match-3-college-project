//
//  GameViewModel.swift
//  ios-match-3-college-project
//
//  ViewModel gry — zarządza planszą, ruchami, dopasowaniami i wynikiem.
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class GameViewModel: ObservableObject {

    // MARK: - Stałe planszy

    let columns = 5
    let rows = 6

    // MARK: - Stan publikowany do widoków

    @Published private(set) var board: [Tile] = []
    @Published private(set) var score = 0
    @Published private(set) var activeEmojis: [String]
    @Published private(set) var selectedIndex: Int?
    @Published private(set) var statusText = "Stuknij dowolne pole, aby zacząć ruch."
    /// Indeksy pól podświetlonych tuż przed usunięciem — UI rysuje je innym kolorem.
    @Published private(set) var highlightedIndexes: Set<Int> = []
    /// Flaga końca gry — brak legalnych ruchów.
    @Published private(set) var isGameOver = false

    /// Blokada interakcji podczas animacji usuwania.
    private var isResolving = false

    // MARK: - Inicjalizacja

    init() {
        activeEmojis = EmojiPool.load()
        startNewGame()
    }

    // MARK: - Akcje publiczne

    /// Resetuje planszę i wynik.
    func startNewGame() {
        score = 0
        selectedIndex = nil
        highlightedIndexes = []
        isResolving = false
        isGameOver = false
        board = makeBoardWithoutMatches()
        statusText = "Stuknij dwa sąsiednie pola, aby zrobić dopasowanie."
        checkForGameOver()
    }

    /// Ustawia nowy zestaw emoji i resetuje grę.
    func applyActiveEmojis(_ emojis: [String]) {
        guard emojis.count == EmojiPool.selectionCount else { return }
        activeEmojis = emojis
        EmojiPool.save(emojis)
        startNewGame()
        statusText = "Zapisano nowe emoji i rozpoczęto nową grę."
    }

    /// Obsługuje stuknięcie kafelka — wybiera pole lub wykonuje zamianę.
    func handleTileTap(at index: Int) {
        guard !isResolving, !isGameOver, board.indices.contains(index) else { return }

        // Jeśli nic nie jest zaznaczone — zaznacz.
        guard let selectedIndex else {
            self.selectedIndex = index
            statusText = "Wybierz sąsiednie pole do zamiany."
            return
        }

        // Stuknięcie tego samego pola — anuluj.
        if selectedIndex == index {
            self.selectedIndex = nil
            statusText = "Ruch anulowany. Wybierz inne pole."
            return
        }

        // Pola nie sąsiadują — zmień zaznaczenie.
        guard areNeighbors(selectedIndex, index) else {
            self.selectedIndex = index
            statusText = "Pole zmienione. Teraz wybierz sąsiednie emoji."
            return
        }

        attemptSwap(first: selectedIndex, second: index)
    }

    // MARK: - Logika ruchu

    private func attemptSwap(first: Int, second: Int) {
        swapTiles(first, second)

        let matches = findMatches()
        guard !matches.isEmpty else {
            // Brak dopasowania — cofamy zamianę.
            swapTiles(first, second)
            selectedIndex = nil
            statusText = "Ruch musi tworzyć linię co najmniej 3 takich samych emoji."
            return
        }

        selectedIndex = nil
        Task { await resolveBoard(initialMatches: matches) }
    }

    /// Pętla rozwiązywania — podświetla, czeka sekundę, usuwa i sprawdza kaskadę.
    private func resolveBoard(initialMatches: Set<Int>) async {
        isResolving = true
        var matches = initialMatches
        var cascadeCount = 0

        while !matches.isEmpty {
            cascadeCount += 1

            // Podświetl dopasowane pola i poczekaj sekundę, żeby gracz zobaczył co znika.
            highlightedIndexes = matches
            statusText = "Dopasowanie znalezione!"
            try? await Task.sleep(for: .seconds(1))

            score += matches.count * 10
            highlightedIndexes = []
            board = refilledBoard(removing: matches)
            matches = findMatches()
        }

        isResolving = false
        statusText = cascadeCount > 1
            ? "Świetnie! Powstał łańcuch \(cascadeCount)x."
            : "Dopasowanie zaliczone."

        checkForGameOver()
    }

    // MARK: - Sprawdzanie końca gry

    /// Sprawdza czy istnieje przynajmniej jeden legalny ruch. Jeśli nie — kończy grę.
    private func checkForGameOver() {
        if !hasLegalMove() {
            isGameOver = true
            statusText = "Koniec gry! Brak dostępnych ruchów. Wynik: \(score)"
        }
    }

    /// Symuluje każdą możliwą zamianę sąsiednich pól i sprawdza czy daje dopasowanie.
    private func hasLegalMove() -> Bool {
        for row in 0..<rows {
            for col in 0..<columns {
                let idx = flatIndex(row: row, col: col)

                // Sprawdź zamianę w prawo.
                if col + 1 < columns {
                    let rightIdx = flatIndex(row: row, col: col + 1)
                    if swapProducesMatch(idx, rightIdx) { return true }
                }

                // Sprawdź zamianę w dół.
                if row + 1 < rows {
                    let belowIdx = flatIndex(row: row + 1, col: col)
                    if swapProducesMatch(idx, belowIdx) { return true }
                }
            }
        }
        return false
    }

    /// Tymczasowo zamienia dwa kafelki, sprawdza dopasowania i cofa zamianę.
    private func swapProducesMatch(_ a: Int, _ b: Int) -> Bool {
        board.swapAt(a, b)
        let matched = !findMatches().isEmpty
        board.swapAt(a, b)
        return matched
    }

    // MARK: - Generowanie planszy

    /// Tworzy planszę bez żadnych gotowych dopasowań.
    private func makeBoardWithoutMatches() -> [Tile] {
        var newBoard: [Tile] = []
        newBoard.reserveCapacity(rows * columns)

        for row in 0..<rows {
            for col in 0..<columns {
                var forbidden = Set<String>()

                // Nie pozwalamy utworzyć gotowego matcha już podczas startu gry.
                if col >= 2 {
                    let left = newBoard[flatIndex(row: row, col: col - 1)].emoji
                    let farLeft = newBoard[flatIndex(row: row, col: col - 2)].emoji
                    if left == farLeft { forbidden.insert(left) }
                }
                if row >= 2 {
                    let above = newBoard[flatIndex(row: row - 1, col: col)].emoji
                    let twoAbove = newBoard[flatIndex(row: row - 2, col: col)].emoji
                    if above == twoAbove { forbidden.insert(above) }
                }

                newBoard.append(Tile(emoji: randomEmoji(excluding: forbidden)))
            }
        }
        return newBoard
    }

    // MARK: - Dopasowania

    /// Znajduje wszystkie indeksy pasujących serii (3+ w rzędzie/kolumnie).
    private func findMatches() -> Set<Int> {
        guard !board.isEmpty else { return [] }
        var matched = Set<Int>()

        // Szukaj poziomych serii.
        for row in 0..<rows {
            var runStart = 0
            var current = board[flatIndex(row: row, col: 0)].emoji

            for col in 1...columns {
                let continues = col < columns
                    && board[flatIndex(row: row, col: col)].emoji == current

                if continues { continue }

                if col - runStart >= 3 {
                    for c in runStart..<col {
                        matched.insert(flatIndex(row: row, col: c))
                    }
                }
                if col < columns {
                    runStart = col
                    current = board[flatIndex(row: row, col: col)].emoji
                }
            }
        }

        // Szukaj pionowych serii.
        for col in 0..<columns {
            var runStart = 0
            var current = board[flatIndex(row: 0, col: col)].emoji

            for row in 1...rows {
                let continues = row < rows
                    && board[flatIndex(row: row, col: col)].emoji == current

                if continues { continue }

                if row - runStart >= 3 {
                    for r in runStart..<row {
                        matched.insert(flatIndex(row: r, col: col))
                    }
                }
                if row < rows {
                    runStart = row
                    current = board[flatIndex(row: row, col: col)].emoji
                }
            }
        }

        return matched
    }

    // MARK: - Uzupełnianie planszy

    /// Usuwa dopasowane kafelki i wypełnia puste miejsca nowymi od góry.
    private func refilledBoard(removing matchedIndexes: Set<Int>) -> [Tile] {
        var next = board

        for col in 0..<columns {
            // Zbierz ocalałe kafelki w kolumnie (od góry do dołu).
            var survivors: [Tile] = []
            for row in 0..<rows {
                let idx = flatIndex(row: row, col: col)
                if !matchedIndexes.contains(idx) {
                    survivors.append(board[idx])
                }
            }

            // Wygeneruj brakujące kafelki i dołóż na górze.
            let missing = rows - survivors.count
            let fresh = (0..<missing).map { _ in Tile(emoji: randomEmoji()) }
            let rebuilt = fresh + survivors

            for row in 0..<rows {
                next[flatIndex(row: row, col: col)] = rebuilt[row]
            }
        }

        return next
    }

    // MARK: - Helpery

    private func swapTiles(_ a: Int, _ b: Int) {
        board.swapAt(a, b)
    }

    private func areNeighbors(_ a: Int, _ b: Int) -> Bool {
        let rowA = a / columns, colA = a % columns
        let rowB = b / columns, colB = b % columns
        return abs(rowA - rowB) + abs(colA - colB) == 1
    }

    private func flatIndex(row: Int, col: Int) -> Int {
        row * columns + col
    }

    private func randomEmoji(excluding forbidden: Set<String> = []) -> String {
        let candidates = activeEmojis.filter { !forbidden.contains($0) }
        return candidates.randomElement() ?? activeEmojis.randomElement() ?? EmojiPool.defaultActive[0]
    }
}
