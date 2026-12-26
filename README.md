# Arcade-Tycoon

Roblox-Tycoon: Du startest mit einem Arcade-Automaten, Gäste kommen und bezahlen, die Spielhalle wächst auf bis zu vier Etagen (Arcade-Automaten, Airhockey und Tanzen, Rennen und Flipper, Galaxie-Lounge).
Dazu kommen Aufträge, Tagesbonus, eine Goldene Minute mit doppelten Einnahmen, Autos mit Garage und Gästefahrten sowie die Neueröffnung mit dauerhaftem Bonus.
Bis zu 10 Spieler bauen nebeneinander an einer Straße.

## Starten

Die fertige Spieldatei liegt in `spiel/ArcadeTycoon.rbxl`. Selbst bauen:

`rojo build -o build/ArcadeTycoon.rbxl`, die Datei in Roblox Studio öffnen und F5 drücken.
Karte und Spielhallen entstehen erst beim Start, vorher ist die Welt leer.

Zum Entwickeln: `rojo serve` und das Rojo-Plugin in Studio.

## Veröffentlichen

- Datei in Studio öffnen, mit Alt+P über das bestehende Spiel veröffentlichen, höchstens **10 Spieler** pro Server.
- `bilder/Symbol.png` ist das Spielsymbol, `bilder/Hintergrundbild.png` das Vorschaubild und der Ladebildschirm.
- Der Speicher heißt weiter `CasinoTycoon_v1`, damit alte Spielstände gültig bleiben.

## Regeln, die im Code bleiben müssen

Der Fragebogen zur Altersfreigabe verlangt, dass **keine Glücksspiel-Bilder** vorkommen, auch keine unspielbaren
([Richtlinie](https://create.roblox.com/docs/production/promotion/content-maturity)). Deshalb:

- Keine Spielautomaten mit Walzen, kein Roulette, keine Karten, Würfel oder Chips, keine Greifautomaten oder Gewinnspiele.
- Gäste zahlen feste Beträge, ohne Zufall.
- Kein Alkohol (die Snackbar verkauft Saft und Popcorn).

## Aufbau

- `src/shared/Config.luau`: alle Preise, Einnahmen, Positionen
- `src/shared/Economy.luau`: Rechenlogik
- `src/shared/Figure.luau`, `Theme.luau`: Figuren und Farben
- `src/server/Tycoon.luau`: eine Spielhalle mit Käufen, Gästen, Aufträgen, Fahrten
- `src/server/World.luau`, `Building.luau`, `Stations.luau`, `Decor.luau`, `SmallDecor.luau` (Kleinigkeiten für den Anfang), `Car.luau`: alle Modelle, gebaut mit `Kit.luau`
- `src/server/DataService.luau`: Speichern
- `src/first`: Ladebildschirm
- `src/client`: Anzeige, Musik und Kassensound (`Music.luau`, nur Aufnahmen offizieller Partner aus dem Creator Store), Gästefiguren, Animationen, Autosteuerung

## Tests

Mit [Lune](https://lune-org.github.io/docs):

```
lune run tests/run.luau      # Regeln, Gäste, Speichern
lune run tests/server.luau   # Beitreten, Verlassen, Speichern mit 11 Spielern
lune run tests/client.luau   # Anzeige und Animationen
lune run tests/pacing.luau   # spielt durch und zeigt das Tempo
```
