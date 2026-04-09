//
//  EmojiSettingsView.swift
//  ios-match-3-college-project
//
//  View — ekran wyboru 5 emoji z 20 dostępnych.
//

import SwiftUI

struct EmojiSettingsView: View {
    @ObservedObject var game: GameViewModel
    @Environment(\.dismiss) private var dismiss

    @StateObject private var settings: EmojiSettingsViewModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    init(game: GameViewModel) {
        self.game = game
        _settings = StateObject(wrappedValue: EmojiSettingsViewModel(currentSelection: game.activeEmojis))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    infoCard
                    selectedCard
                    emojiGrid
                }
                .padding(20)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Ustawienia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zamknij") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") { saveAndDismiss() }
                        .disabled(!settings.isSelectionComplete)
                }
            }
        }
    }

    // MARK: - Karta informacyjna

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Wybór emoji")
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text("Wybierz 5 emoji z 20 dostępnych. Ten zestaw będzie używany przy tworzeniu nowej planszy.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))

            Text(settings.helperText)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(settings.isSelectionComplete ? .green : .white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    // MARK: - Karta aktualnego wyboru

    private var selectedCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Aktualny wybór: \(settings.draftSelection.count)/\(EmojiPool.selectionCount)")
                .font(.headline)
                .foregroundStyle(.white)

            HStack(spacing: 8) {
                ForEach(Array(settings.draftSelection.enumerated()), id: \.offset) { index, emoji in
                    ZStack(alignment: .topTrailing) {
                        Text(emoji)
                            .font(.system(size: 24))
                            .frame(width: 48, height: 48)
                            .background(Color.white.opacity(0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                        Text("\(index + 1)")
                            .font(.caption2.bold())
                            .foregroundStyle(.black)
                            .padding(5)
                            .background(Color.white)
                            .clipShape(Circle())
                            .offset(x: 6, y: -6)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    // MARK: - Siatka emoji do wyboru

    private var emojiGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(EmojiPool.all, id: \.self) { emoji in
                Button {
                    settings.toggleSelection(for: emoji)
                } label: {
                    EmojiOptionView(
                        emoji: emoji,
                        selectionOrder: settings.selectionOrder(for: emoji)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Zapis

    private func saveAndDismiss() {
        game.applyActiveEmojis(settings.draftSelection)
        dismiss()
    }
}
