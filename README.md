# ios-match-3-college-project

Minimalistyczna gra iOS w stylu **match-3** napisana w **SwiftUI**.

## Co jest w aplikacji

- plansza **5x6** z emoji (5 w poziomie, 6 w pionie),
- wynik i przycisk ustawien u gory,
- drugi ekran do wyboru **dokladnie 5 emoji z 20 dostepnych**,
- prosta logika ruchu: gracz wybiera dwa sasiednie pola, aby wykonac zamiane,
- wykrywanie konca gry, gdy brak legalnych ruchow.

## Struktura (MVVM)

```
Model/
  Tile.swift              – model pojedynczego kafelka
  EmojiPool.swift         – pula emoji, zapis/odczyt UserDefaults
ViewModel/
  GameViewModel.swift     – logika planszy, ruchów, dopasowań i wyniku
  EmojiSettingsViewModel.swift – roboczy wybór emoji w ustawieniach
View/
  GameView.swift          – główny ekran gry
  BoardView.swift         – siatka 4×5 planszy
  TileView.swift          – pojedynczy kafelek
  EmojiSettingsView.swift – ekran wyboru emoji
  EmojiOptionView.swift   – kafelek opcji w siatce ustawień
```
