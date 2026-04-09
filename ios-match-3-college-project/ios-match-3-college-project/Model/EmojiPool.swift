//
//  EmojiPool.swift
//  ios-match-3-college-project
//
//  Model danych — pula dostępnych emoji i zapis wyboru gracza.
//

import Foundation

/// Zawiera stałe dotyczące emoji: pełną pulę 20 ikon, domyślny zestaw 5
/// oraz metody zapisu/odczytu wyboru gracza z UserDefaults.
enum EmojiPool {

    /// Ile emoji gracz musi wybrać do gry.
    static let selectionCount = 5

    /// Domyślny zestaw aktywnych emoji (używany przy pierwszym uruchomieniu).
    static let defaultActive: [String] = ["🍎", "🍋", "🍇", "🍒", "🥝"]

    /// Pełna pula 20 emoji do wyboru.
    static let all: [String] = [
        "🍎", "🍋", "🍇", "🍒", "🥝",
        "🍉", "🍓", "🍑", "🍍", "🥕",
        "🍄", "🌸", "⭐️", "🌙", "☀️",
        "🔥", "💎", "🪐", "🫐", "🍊",
    ]

    // MARK: - Persistence

    private static let storageKey = "activeMatch3Emojis"

    /// Zapisuje wybrany zestaw emoji w UserDefaults.
    static func save(_ emojis: [String]) {
        UserDefaults.standard.set(emojis, forKey: storageKey)
    }

    /// Wczytuje zapisany zestaw emoji. Jeśli brak lub nieprawidłowy — zwraca domyślny.
    static func load() -> [String] {
        guard let stored = UserDefaults.standard.stringArray(forKey: storageKey) else {
            return defaultActive
        }

        // Filtrujemy duplikaty i emoji spoza puli.
        var unique: [String] = []
        for emoji in stored where all.contains(emoji) && !unique.contains(emoji) {
            unique.append(emoji)
        }

        return unique.count == selectionCount ? unique : defaultActive
    }
}
