//
//  EmojiSettingsViewModel.swift
//  ios-match-3-college-project
//
//  ViewModel ustawień — zarządza roboczym wyborem emoji.
//

import Combine
import Foundation

@MainActor
final class EmojiSettingsViewModel: ObservableObject {

    /// Roboczy wybór gracza — edytowany na ekranie ustawień.
    @Published var draftSelection: [String]
    @Published var helperText: String

    init(currentSelection: [String]) {
        draftSelection = currentSelection
        helperText = "Wybierz dokładnie \(EmojiPool.selectionCount) emoji."
    }

    /// Czy gracz wybrał wymaganą liczbę emoji.
    var isSelectionComplete: Bool {
        draftSelection.count == EmojiPool.selectionCount
    }

    /// Dodaje lub usuwa emoji z roboczego wyboru.
    func toggleSelection(for emoji: String) {
        if let index = draftSelection.firstIndex(of: emoji) {
            draftSelection.remove(at: index)
        } else {
            guard draftSelection.count < EmojiPool.selectionCount else {
                helperText = "Masz już 5 emoji. Odznacz jedno z nich, aby dodać inne."
                return
            }
            draftSelection.append(emoji)
        }

        helperText = isSelectionComplete
            ? "Gotowe. Możesz zapisać zestaw."
            : "Wybierz jeszcze \(EmojiPool.selectionCount - draftSelection.count) emoji."
    }

    /// Numer kolejności zaznaczenia (1-based) lub nil.
    func selectionOrder(for emoji: String) -> Int? {
        draftSelection.firstIndex(of: emoji).map { $0 + 1 }
    }
}
