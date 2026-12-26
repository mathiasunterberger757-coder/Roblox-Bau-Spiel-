# Brüte ein Brainrot! / Sit on a Brainrot Egg!

Roblox-Spiel für bis zu 8 Spieler. Eine Riesenhenne legt Eier aufs Fließband, man kauft sie, setzt sich drauf und brütet sie aus. Wer mithilft, macht das Ei wärmer.
Heraus kommen 35 eigene Kreaturen, die Münzen verdienen, auch in Gold, Diamant und Regenbogen.
Dazu Verschmelzen, Eierbuch, Tauschen, Umzug, Tagesbonus, Aufgaben und Ereignisse für den ganzen Server. Texte auf Deutsch und Englisch.

Das Arcade-Tycoon im Hauptordner ist ein eigenes Spiel und hat hiermit nichts zu tun.

## Starten

`rojo build -o build/BrueteEinBrainrot.rbxl` in diesem Ordner, Datei in Studio öffnen, F5. Fertige Datei: `spiel/BrueteEinBrainrot.rbxl`.
Höfe und Kreaturen entstehen erst beim Start, vorher ist die Welt leer. Beim Veröffentlichen höchstens **8 Spieler** pro Server einstellen.

## Regeln, die im Code bleiben müssen

- **Nichts gegen Robux verkaufen, was mit Zufall zu tun hat**: keine Eier, keine Münzen, kein Glück, keine Brutzeit. Münzen kaufen Eier, also wären auch gekaufte Münzen ein
  [bezahlter Zufallsgegenstand](https://create.roblox.com/docs/production/monetization/paid-random-items) mit Pflichten je nach Land. Zurzeit gibt es gar keine Robux-Käufe.
- Die Chancen stehen trotzdem offen im Eierbuch und stimmen mit der Ziehung überein (`tests/run.luau` prüft das).
- Keine Glücksspiel-Bilder (Walzen, Karten, Würfel, Chips).
- Nur eigene Kreaturen und Namen. Bekannte Brainrot-Figuren sind Gegenstand von Rechtsstreiten.

## Aufbau

- `src/shared/Config.luau`: alle Preise, Zeiten, Chancen, Namen, Positionen; `Economy.luau`: Rechenregeln
- `src/shared/Creatures.luau`, `Eggs.luau`, `Props.luau`: alle Modelle, gebaut mit `Build.luau`
- `src/server/Farm.luau`: ein Hof mit allen Regeln; `Trade.luau`: Tauschen; `DataService.luau`: Speichern; `World.luau`: Landschaft
- `src/client`: Der Server verschickt nur Attribute, `Yards.luau` und `Belt.luau` bauen daraus Höfe und Band. `Hud.luau`, `Windows.luau`, `Reveal.luau`: Oberfläche

## Tests (mit [Lune](https://lune-org.github.io/docs), in diesem Ordner)

```
lune run tests/run.luau      # Regeln, Chancen, Spielstände
lune run tests/game.luau     # Server und Client zusammen: brüten, kaufen, tauschen, speichern
lune run tests/pacing.luau 1 # Bot spielt durch und zeigt das Tempo
```
