# INSTRUKCJA — Pytania i odpowiedzi do obrony projektu

Poniżej znajduje się 25 pytań, jakie może zadać wykładowca, wraz z dokładnymi odpowiedziami i odniesieniami do kodu.

---

## 1. Jaka architektura została użyta i jak jest zorganizowany projekt?

**Odpowiedź:** Projekt wykorzystuje wzorzec **MVVM (Model–View–ViewModel)**. Struktura folderów:

- `Model/` — czyste dane: `Tile.swift` (kafelek) i `EmojiPool.swift` (pula emoji + persystencja).
- `ViewModel/` — logika biznesowa: `GameViewModel.swift` (gra) i `EmojiSettingsViewModel.swift` (ustawienia).
- `View/` — interfejs użytkownika: `GameView`, `BoardView`, `TileView`, `EmojiSettingsView`, `EmojiOptionView`.

**Miejsce w kodzie:** cała struktura folderów w `ios-match-3-college-project/ios-match-3-college-project/`.

> **Ciekawostka:** W MVVM View nie zna szczegółów logiki — tylko obserwuje dane z ViewModelu przez `@Published`. Dzięki temu łatwo testować ViewModel bez uruchamiania UI.

---

## 2. Czym jest `@StateObject` i dlaczego używamy go w `GameView`?

**Odpowiedź:** `@StateObject` tworzy i **posiada** instancję `ObservableObject`. SwiftUI gwarantuje, że obiekt zostanie utworzony tylko raz i przetrwa przebudowy widoku.

**Miejsce w kodzie:** `View/GameView.swift`, linia 11:
```swift
@StateObject private var game = GameViewModel()
```

> **Ciekawostka:** Gdybyśmy użyli `@ObservedObject`, SwiftUI mógłby wielokrotnie tworzyć nową instancję `GameViewModel` przy każdym odświeżeniu widoku nadrzędnego — co resetowałoby grę. `@StateObject` zabezpiecza przed tym.

---

## 3. Jaka jest różnica między `@StateObject` a `@ObservedObject` w tym projekcie?

**Odpowiedź:**
- `@StateObject` — widok jest **właścicielem** obiektu, tworzy go i utrzymuje. Używany w `GameView` (linia 11).
- `@ObservedObject` — widok **tylko obserwuje** obiekt, który dostał z zewnątrz. Używany w `BoardView` (linia 11) i `EmojiSettingsView` (linia 11), które otrzymują `game` od rodzica.

> **Ciekawostka:** Zasada jest prosta — kto tworzy obiekt, używa `@StateObject`. Kto go dostaje — `@ObservedObject`. Złamanie tej zasady prowadzi do utraty stanu.

---

## 4. Jak działa `@Published` i po co jest `private(set)`?

**Odpowiedź:** `@Published` powiadamia SwiftUI o każdej zmianie wartości — widoki automatycznie się odświeżają. `private(set)` oznacza, że tylko ViewModel może zmieniać te właściwości — widoki mogą je czytać, ale nie modyfikować.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 22–30:
```swift
@Published private(set) var board: [Tile] = []
@Published private(set) var score = 0
@Published private(set) var isGameOver = false
```

> **Ciekawostka:** To realizacja zasady **enkapsulacji** — zewnętrzny kod nie może przypadkowo zmodyfikować stanu gry poza kontrolowanymi metodami publicznymi (`handleTileTap`, `startNewGame`).

---

## 5. Po co importujemy `Combine` w ViewModelach?

**Odpowiedź:** Protokół `ObservableObject` i property wrapper `@Published` są zdefiniowane w frameworku **Combine**. Xcode 26 z `SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY` wymaga jawnego importu modułu, z którego pochodzi używany symbol — stąd `import Combine`.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linia 8 oraz `ViewModel/EmojiSettingsViewModel.swift`, linia 8.

> **Ciekawostka:** W starszych wersjach Xcode wystarczył `import SwiftUI`, bo re-eksportował Combine. Nowsze wersje są bardziej restrykcyjne w kwestii widoczności importów.

---

## 6. Co robi `@MainActor` nad klasą ViewModelu?

**Odpowiedź:** `@MainActor` gwarantuje, że **cały kod** klasy wykonuje się na głównym wątku (main thread). Jest to wymagane, bo modyfikujemy `@Published` właściwości, które odświeżają UI — a UI w iOS **musi** być aktualizowane na głównym wątku.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linia 12:
```swift
@MainActor
final class GameViewModel: ObservableObject {
```

> **Ciekawostka:** Bez `@MainActor` moglibyśmy przypadkowo zaktualizować `board` z tła (np. w `Task`), co spowodowałoby crash lub nieokreślone zachowanie UI.

---

## 7. Dlaczego `Tile` ma `let id = UUID()` a nie np. indeks tablicy?

**Odpowiedź:** SwiftUI używa `id` z protokołu `Identifiable` do śledzenia, które elementy w `ForEach` się zmieniły — dzięki temu poprawnie animuje dodawanie/usuwanie kafelków. UUID jest unikalny dla każdej instancji, więc podmiana kafelka (nowe UUID) wyzwala animację.

**Miejsce w kodzie:** `Model/Tile.swift`, linia 12:
```swift
let id = UUID()
```

> **Ciekawostka:** Gdybyśmy użyli indeksu tablicy jako id, SwiftUI nie zauważyłby zamiany kafelka na inny na tej samej pozycji — animacja by nie zadziałała.

---

## 8. Dlaczego `EmojiPool` jest `enum` a nie `struct` lub `class`?

**Odpowiedź:** `EmojiPool` nie potrzebuje instancji — zawiera tylko stałe statyczne i metody statyczne. `enum` bez case'ów **nie da się zainicjalizować**, co jasno komunikuje: „to jest namespace, nie twórz obiektów".

**Miejsce w kodzie:** `Model/EmojiPool.swift`, linia 12:
```swift
enum EmojiPool {
```

> **Ciekawostka:** To popularny wzorzec w Swift nazywany **caseless enum**. Apple używa go np. w `UIFloat`, `CGFloat` itp. Gdybyśmy użyli `struct`, ktoś mógłby przypadkowo napisać `let pool = EmojiPool()`, co nie ma sensu.

---

## 9. Jak walidujemy zapisane emoji przy odczycie z UserDefaults?

**Odpowiedź:** W `EmojiPool.load()` filtrujemy zapisaną tablicę: (1) odrzucamy emoji spoza puli `all`, (2) usuwamy duplikaty, (3) sprawdzamy czy zostało dokładnie 5. Jeśli nie — zwracamy domyślny zestaw.

**Miejsce w kodzie:** `Model/EmojiPool.swift`, linie 38–50:
```swift
var unique: [String] = []
for emoji in stored where all.contains(emoji) && !unique.contains(emoji) {
    unique.append(emoji)
}
return unique.count == selectionCount ? unique : defaultActive
```

> **Ciekawostka:** UserDefaults przechowuje dane jako property list — użytkownik mógłby je ręcznie edytować. Dlatego **zawsze** walidujemy dane odczytane z zewnętrznego źródła. To zasada obrony przed nieprawidłowym stanem (defensive programming).

---

## 10. Jak walidujemy liczbę wybranych emoji na ekranie ustawień?

**Odpowiedź:** Walidacja odbywa się w **dwóch** miejscach:
1. **ViewModel:** `EmojiSettingsViewModel.toggleSelection()` — blokuje dodanie 6. emoji (linia 33).
2. **View:** Przycisk „Zapisz" jest `.disabled(!settings.isSelectionComplete)` — nie da się zapisać niekompletnego zestawu (`EmojiSettingsView.swift`, linia 42).
3. **GameViewModel:** `applyActiveEmojis()` ma `guard emojis.count == EmojiPool.selectionCount` (linia 58).

> **Ciekawostka:** To wzorzec **walidacji wielowarstwowej** — UI zapobiega błędowi, ale logika biznesowa też się zabezpiecza. Dzięki temu nawet gdyby ktoś wywołał `applyActiveEmojis` programowo z błędnymi danymi, gra się nie zepsuje.

---

## 11. Jak działa wykrywanie dopasowań (match detection)?

**Odpowiedź:** Metoda `findMatches()` skanuje planszę w dwóch przejściach:
1. **Poziomo** — dla każdego wiersza szuka ciągów ≥3 takich samych emoji.
2. **Pionowo** — dla każdej kolumny szuka ciągów ≥3 takich samych emoji.

Używa techniki „run-length": zapamiętuje początek serii (`runStart`) i porównuje z aktualnym emoji. Gdy seria się przerywa i ma ≥3 elementów, dodaje ich indeksy do `Set<Int>`.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 210–262.

> **Ciekawostka:** Użycie `Set<Int>` (nie tablicy) zapobiega duplikatom — kafelek na skrzyżowaniu dopasowania poziomego i pionowego zostanie dodany tylko raz.

---

## 12. Jak plansza jest reprezentowana jako tablica 1D zamiast 2D?

**Odpowiedź:** Plansza to płaski `[Tile]` o rozmiarze `rows × columns` (30 elementów). Konwersja wiersz/kolumna → indeks odbywa się przez `flatIndex(row:col:)`:

```swift
private func flatIndex(row: Int, col: Int) -> Int {
    row * columns + col
}
```

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 305–307.

> **Ciekawostka:** Tablica 1D jest szybsza i prostsza niż `[[Tile]]` — unikamy zagnieżdżonych pętli, a SwiftUI łatwo iteruje po płaskiej liście w `ForEach`. Konwersja to proste mnożenie i dzielenie modulo.

---

## 13. Jak sprawdzamy, czy dwa pola sąsiadują?

**Odpowiedź:** Metoda `areNeighbors` oblicza dystans Manhattan (|Δrow| + |Δcol|). Jeśli wynosi dokładnie 1 — pola sąsiadują (góra/dół/lewo/prawo, bez ukosów).

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 299–303:
```swift
private func areNeighbors(_ a: Int, _ b: Int) -> Bool {
    let rowA = a / columns, colA = a % columns
    let rowB = b / columns, colB = b % columns
    return abs(rowA - rowB) + abs(colA - colB) == 1
}
```

> **Ciekawostka:** Dystans Manhattan to metryka używana w grach planszowych — mierzy odległość „po sieci ulic" (bez przekątnych). Nazwa pochodzi od prostokątnej siatki ulic Manhattanu w Nowym Jorku.

---

## 14. Jak działa mechanizm zamiany kafelków i cofania nieprawidłowego ruchu?

**Odpowiedź:** W `attemptSwap` najpierw zamieniamy kafelki (`swapTiles`), potem szukamy dopasowań. Jeśli dopasowań **nie ma** — cofamy zamianę tą samą metodą. To prosty i bezpieczny wzorzec „try and rollback".

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 95–108:
```swift
swapTiles(first, second)
let matches = findMatches()
guard !matches.isEmpty else {
    swapTiles(first, second)  // ← cofnięcie
    ...
}
```

> **Ciekawostka:** `Array.swapAt()` w Swift jest operacją O(1) — zamienia elementy w miejscu bez kopiowania tablicy. Dlatego podwójna zamiana (try + rollback) jest praktycznie bezkosztowa.

---

## 15. Jak działa animacja podświetlania dopasowań przed usunięciem?

**Odpowiedź:** `resolveBoard` jest metodą `async`. Po znalezieniu dopasowania ustawia `highlightedIndexes`, czeka 1 sekundę (`Task.sleep`), a dopiero potem czyści podświetlenie i uzupełnia planszę.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 112–137:
```swift
highlightedIndexes = matches
statusText = "Dopasowanie znalezione!"
try? await Task.sleep(for: .seconds(1))
score += matches.count * 10
highlightedIndexes = []
board = refilledBoard(removing: matches)
```

> **Ciekawostka:** `try? await Task.sleep` — `try?` ignoruje potencjalny `CancellationError`. Gdybyśmy użyli `try await`, anulowanie Task'a (np. przy zamknięciu widoku) rzuciłoby błąd i przerwało pętlę w niespodziewanym miejscu.

---

## 16. Jak działa blokada interakcji podczas animacji?

**Odpowiedź:** Flaga `isResolving` ustawiana jest na `true` na początku `resolveBoard` i na `false` na końcu. `handleTileTap` sprawdza tę flagę jako pierwsze — ignoruje stuknięcia gdy trwa animacja.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`:
- Ustawienie: linia 113 (`isResolving = true`)
- Sprawdzenie: linia 67 (`guard !isResolving, !isGameOver...`)
- Reset: linia 131 (`isResolving = false`)

> **Ciekawostka:** Bez tej blokady gracz mógłby stuknąć kafelek w trakcie usuwania — a `board` byłby w niestabilnym stanie (podświetlone elementy zaraz znikną). To prosty **mutex logiczny** bez potrzeby użycia prawdziwych locków.

---

## 17. Jak generujemy planszę bez gotowych dopasowań?

**Odpowiedź:** `makeBoardWithoutMatches()` wypełnia planszę od lewej do prawej, od góry do dołu. Dla każdego pola sprawdza, czy wstawienie emoji nie utworzy serii 3 z dwoma wcześniejszymi sąsiadami (w lewo i w górę). Zakazane emoji trafiają do `forbidden`, a losowanie omija je.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 182–206:
```swift
if col >= 2 {
    let left = newBoard[flatIndex(row: row, col: col - 1)].emoji
    let farLeft = newBoard[flatIndex(row: row, col: col - 2)].emoji
    if left == farLeft { forbidden.insert(left) }
}
```

> **Ciekawostka:** Wystarczy sprawdzić 2 sąsiadów w lewo i 2 w górę — nie musimy patrzeć w prawo ani w dół, bo te pola jeszcze nie istnieją. To gwarantuje brak matchów przy O(n) złożoności.

---

## 18. Jak działa uzupełnianie planszy po usunięciu (refill)?

**Odpowiedź:** `refilledBoard` przetwarza planszę **kolumna po kolumnie**: zbiera ocalałe kafelki (`survivors`), generuje brakujące (`fresh`) i składa kolumnę: nowe na górze, stare na dole. Symuluje to „grawitację" — kafelki spadają w dół.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 266–291.

> **Ciekawostka:** Kolejność `fresh + survivors` jest kluczowa — nowe kafelki lądują na początku tablicy (czyli wizualnie na górze siatki), co wygląda jak spadanie z góry.

---

## 19. Jak wykrywamy koniec gry (brak legalnych ruchów)?

**Odpowiedź:** `hasLegalMove()` sprawdza **każdą parę sąsiednich pól** (w prawo i w dół — wystarczy, bo zamiana jest symetryczna). Dla każdej pary tymczasowo zamienia kafelki, sprawdza dopasowanie i cofa zamianę.

**Miejsce w kodzie:** `ViewModel/GameViewModel.swift`, linie 150–177:
```swift
private func swapProducesMatch(_ a: Int, _ b: Int) -> Bool {
    board.swapAt(a, b)
    let matched = !findMatches().isEmpty
    board.swapAt(a, b)  // cofnięcie
    return matched
}
```

> **Ciekawostka:** Wystarczy sprawdzać zamianę w prawo i w dół (nie w lewo i w górę), bo zamiana A↔B jest taka sama jak B↔A. To redukuje liczbę sprawdzeń o połowę. Dla planszy 5×6 to maksymalnie ~49 symulacji — pomijalny koszt.

---

## 20. Jak działa gest swipe w górę otwierający ustawienia?

**Odpowiedź:** Na `ZStack` ekranu gry nałożony jest `DragGesture`. Po zakończeniu gestu sprawdzamy, czy przesunięcie pionowe jest < -60 (w górę) i czy przesunięcie poziome jest małe (< 100, żeby odfiltrować ukośne gesty).

**Miejsce w kodzie:** `View/GameView.swift`, linie 47–55:
```swift
.gesture(
    DragGesture(minimumDistance: 60)
        .onEnded { value in
            if value.translation.height < -60 && abs(value.translation.width) < 100 {
                showsSettings = true
            }
        }
)
```

> **Ciekawostka:** `DragGesture(minimumDistance: 60)` ignoruje drobne ruchy palca — zapobiega przypadkowemu otwarciu ustawień przy próbie stuknięcia kafelka. To tzw. **dead zone** gestu.

---

## 21. Jak działa `.fullScreenCover` i dlaczego nie `sheet`?

**Odpowiedź:** `.fullScreenCover` prezentuje widok na pełnym ekranie — nie widać poprzedniego ekranu pod spodem. Jest kontrolowany przez `$showsSettings` — SwiftUI automatycznie go pokazuje/chowa.

**Miejsce w kodzie:** `View/GameView.swift`, linie 56–58:
```swift
.fullScreenCover(isPresented: $showsSettings) {
    EmojiSettingsView(game: game)
}
```

> **Ciekawostka:** `sheet` zostawia widoczny kawałek poprzedniego ekranu i pozwala zamknąć gestem w dół. `fullScreenCover` wymaga jawnego zamknięcia — lepsze dla ekranu ustawień, bo chcemy kontrolować moment zapisu.

---

## 22. Dlaczego `EmojiSettingsView` używa `@StateObject` dla ViewModelu, a `@ObservedObject` dla gry?

**Odpowiedź:**
- `@StateObject private var settings` — ekran ustawień **tworzy i posiada** swój ViewModel z roboczym wyborem (linia 14). Dopóki ekran żyje, roboczy wybór jest zachowany.
- `@ObservedObject var game` — gra jest przekazywana z rodzica, ekran ustawień jej nie posiada (linia 11).

**Miejsce w kodzie:** `View/EmojiSettingsView.swift`, linie 11 i 14.

> **Ciekawostka:** `_settings = StateObject(wrappedValue: ...)` w init to jedyny sposób na zainicjalizowanie `@StateObject` z dynamiczną wartością. Standardowy `@StateObject private var settings = ...` nie pozwala na przekazanie parametrów.

---

## 23. Jak `TileView` zmienia wygląd w zależności od stanu kafelka?

**Odpowiedź:** `TileView` przyjmuje trzy stany: `isSelected` (żółty) i `isHighlighted` (czerwony — zaraz zniknie) oraz normalny (szary). Computed properties `tileBackground` i `tileBorder` zwracają odpowiedni kolor.

**Miejsce w kodzie:** `View/TileView.swift`, linie 38–48:
```swift
private var tileBackground: Color {
    if isHighlighted { return Color.red.opacity(0.45) }
    if isSelected { return Color.yellow.opacity(0.35) }
    return Color.white.opacity(0.14)
}
```

> **Ciekawostka:** Kolejność `if` ma znaczenie — `isHighlighted` sprawdzamy przed `isSelected`, bo kafelek może być jednocześnie zaznaczony i podświetlony (np. gracz zaznaczył pole, które jest częścią dopasowania). Priorytet: czerwony > żółty > szary.

---

## 24. Jak `LazyVGrid` tworzy siatkę planszy i skąd wie ile ma kolumn?

**Odpowiedź:** `LazyVGrid` przyjmuje tablicę `GridItem` — każdy element to jedna kolumna. `BoardView` tworzy tę tablicę dynamicznie na podstawie `game.columns`, więc zmiana rozmiaru planszy w ViewModelu automatycznie zmienia siatkę.

**Miejsce w kodzie:** `View/BoardView.swift`, linie 13–18:
```swift
private var gridColumns: [GridItem] {
    Array(
        repeating: GridItem(.fixed(BoardLayout.tileSize), spacing: BoardLayout.gridSpacing),
        count: game.columns
    )
}
```

> **Ciekawostka:** `LazyVGrid` jest „leniwy" (lazy) — tworzy widoki kafelków dopiero gdy są widoczne na ekranie. Dla naszej planszy 5×6 = 30 elementów to nie ma znaczenia, ale przy większych planszach oszczędza pamięć i CPU. `.fixed()` oznacza stałą szerokość kolumny — alternatywy to `.flexible()` (dopasuj do miejsca) i `.adaptive()` (ile się zmieści).

---

## 25. Jak wygląda przepływ danych w całej aplikacji (data flow)?

**Odpowiedź:** Przepływ danych w MVVM:

1. **App** (`ios_match_3_college_projectApp`) → tworzy `GameView`.
2. **GameView** (`@StateObject`) → tworzy i posiada `GameViewModel`.
3. **GameView** → przekazuje `game` do `BoardView` i `EmojiSettingsView` jako `@ObservedObject`.
4. **BoardView** → odczytuje `game.board`, `game.selectedIndex`, `game.highlightedIndexes` i przekazuje dane do `TileView`.
5. **TileView** → wywołuje `game.handleTileTap(at:)` przez closure `action`.
6. **EmojiSettingsView** (`@StateObject`) → tworzy `EmojiSettingsViewModel` z kopią aktualnych emoji.
7. **EmojiSettingsView** → przy zapisie wywołuje `game.applyActiveEmojis(settings.draftSelection)`.
8. **GameViewModel** → zmienia `@Published` właściwości → SwiftUI automatycznie odświeża widoki.

**Kluczowa zasada:** dane płyną **w dół** (parent → child) przez parametry, a akcje płyną **w górę** przez wywołania metod ViewModelu.

> **Ciekawostka:** Ten jednokierunkowy przepływ danych (unidirectional data flow) to fundament SwiftUI. Eliminuje problem „kto zmienił ten stan?" — zawsze wiadomo, bo tylko ViewModel modyfikuje `@Published` właściwości, a widoki jedynie reagują na zmiany.
