//
//  Tile.swift
//  ios-match-3-college-project
//
//  Model planszy — pojedynczy kafelek z emoji.
//

import Foundation

/// Jeden kafelek na planszy. Identifiable pozwala SwiftUI śledzić animacje.
struct Tile: Identifiable, Equatable {
    let id = UUID()
    let emoji: String
}
