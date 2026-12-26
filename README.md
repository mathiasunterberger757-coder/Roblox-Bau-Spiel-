# Casino-Tycoon (Arbeitstitel)

Roblox-Tycoon: Du startest mit einem Spielautomaten, Gäste kommen und bezahlen, das Casino wächst auf bis zu vier Etagen (Automaten, Roulette und Würfel, Karten, VIP-Lounge).
Dazu kommen Aufträge, Tagesbonus, eine Goldene Minute mit doppelten Einnahmen, Autos mit Garage und Gästefahrten sowie die Neueröffnung mit dauerhaftem Bonus.
Bis zu 10 Spieler bauen nebeneinander an einer Straße.

## Starten

Die fertige Spieldatei liegt in `spiel/CasinoTycoon.rbxl`. Selbst bauen:

`rojo build -o build/CasinoTycoon.rbxl`, die Datei in Roblox Studio öffnen und F5 drücken.
Karte und Casinos entstehen erst beim Start, vorher ist die Welt leer.

Zum Entwickeln: `rojo serve` und das Rojo-Plugin in Studio.

## Vor dem Veröffentlichen

- Spieleinstellungen: höchstens **10 Spieler** pro Server.
- Speichern in Studio testen: Spiel veröffentlichen, dann unter Sicherheit den Studio-Zugriff auf API-Dienste einschalten.
- Fragebogen zur Altersfreigabe: „nicht spielbare Glücksspielinhalte“ angeben. Das Spiel ist dann ab 13.

## Regeln, die im Code bleiben müssen

Roblox verbietet spielbares Glücksspiel, auch simuliertes
([Richtlinie](https://create.roblox.com/docs/production/promotion/content-maturity)). Deshalb:

- Nur NPC-Gäste benutzen die Geräte. Spieler können nichts bedienen, setzen oder gewinnen.
- Gäste zahlen feste Beträge, ohne Zufall.
- Kein Alkohol (die Snackbar verkauft Saft und Popcorn), sonst wäre das Spiel erst ab 18.

## Aufbau

- `src/shared/Config.luau`: alle Preise, Einnahmen, Positionen
- `src/shared/Economy.luau`: Rechenlogik
- `src/shared/Figure.luau`, `Theme.luau`: Figuren und Farben
- `src/server/Tycoon.luau`: ein Casino mit Käufen, Gästen, Aufträgen, Fahrten
- `src/server/World.luau`, `Building.luau`, `Stations.luau`, `Decor.luau`, `Car.luau`: alle Modelle, gebaut mit `Kit.luau`
- `src/server/DataService.luau`: Speichern
- `src/client`: Anzeige, Gästefiguren, Animationen, Autosteuerung

## Tests

Mit [Lune](https://lune-org.github.io/docs):

```
lune run tests/run.luau      # Regeln, Gäste, Speichern
lune run tests/server.luau   # Beitreten, Verlassen, Speichern mit 11 Spielern
lune run tests/client.luau   # Anzeige und Animationen
lune run tests/pacing.luau   # spielt durch und zeigt das Tempo
```
