//
//  GameView.swift
//  ios-match-3-college-project
//
//  View — główny ekran gry z wynikiem, statusem i przyciskiem ustawień.
//

import SwiftUI

struct GameView: View {
    @StateObject private var game = GameViewModel()
    @State private var showsSettings = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 16) {
                header
                statusCard

                Spacer()

                BoardView(game: game)

                Button("Nowa gra") {
                    game.startNewGame()
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.16))
                .clipShape(Capsule())

                Spacer(minLength: 20)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)

            // Overlay końca gry — przyciemnia planszę i pokazuje wynik.
            if game.isGameOver {
                gameOverOverlay
            }
        }
        // Gest swipe w górę otwiera ustawienia.
        .gesture(
            DragGesture(minimumDistance: 60)
                .onEnded { value in
                    if value.translation.height < -60 && abs(value.translation.width) < 100 {
                        showsSettings = true
                    }
                }
        )
        .fullScreenCover(isPresented: $showsSettings) {
            EmojiSettingsView(game: game)
        }
    }

    // MARK: - Game Over

    private var gameOverOverlay: some View {
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Koniec gry!")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("Wynik: \(game.score)")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.85))

                Button("Zagraj ponownie") {
                    game.startNewGame()
                }
                .font(.headline)
                .foregroundStyle(.black)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(Color.white)
                .clipShape(Capsule())
            }
        }
    }

    // MARK: - Nagłówek z wynikiem i przyciskiem ustawień

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Wynik")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))

                Text("\(game.score)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            Spacer()

            Button {
                showsSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color.white.opacity(0.16))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Ustawienia emoji")
        }
    }

    // MARK: - Karta statusu

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(game.statusText)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)

            Text("Aktywne emoji: \(game.activeEmojis.joined(separator: " "))")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview {
    GameView()
}
