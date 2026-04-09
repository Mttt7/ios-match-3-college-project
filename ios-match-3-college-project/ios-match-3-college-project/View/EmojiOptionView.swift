//
//  EmojiOptionView.swift
//  ios-match-3-college-project
//
//  View — pojedyncza opcja emoji w siatce ustawień.
//

import SwiftUI

struct EmojiOptionView: View {
    let emoji: String
    let selectionOrder: Int?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(selectionOrder == nil ? Color.white.opacity(0.12) : Color.yellow.opacity(0.30))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(
                            selectionOrder == nil ? Color.white.opacity(0.18) : Color.yellow,
                            lineWidth: selectionOrder == nil ? 1 : 2
                        )
                }
                .frame(height: 74)

            Text(emoji)
                .font(.system(size: 34))

            // Numerek kolejności zaznaczenia w prawym górnym rogu.
            if let selectionOrder {
                VStack {
                    HStack {
                        Spacer()
                        Text("\(selectionOrder)")
                            .font(.caption.bold())
                            .foregroundStyle(.black)
                            .padding(6)
                            .background(Color.white)
                            .clipShape(Circle())
                            .padding(6)
                    }
                    Spacer()
                }
            }
        }
        .frame(height: 74)
    }
}
