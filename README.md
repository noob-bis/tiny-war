# Tiny War

A small turn-based strategy game made in Godot for COMP214 Project Management (Business Information System) at Saskatchewan Polytechnic. Two players share one computer, Humans against Monsters.

Version 1.0.0

**Play it in your browser:** https://noob-bis.github.io/tiny-war/

## How to play

- Destroy the enemy base. After 40 turns, the player with more base HP wins. If it is a tie, the bigger army wins.
- A coin flip picks who goes first. The second player gets 30 extra coins.
- On your turn, deploy units next to your base, move, attack, then click End Turn.
- Each unit can move once and attack once per turn. A new unit waits until your next turn.
- Melee beats Ranged, Ranged beats Tank, Tank beats Melee.
- Each base has 60 HP and hits enemies that end their turn next to it.
- Hold the flag zone in the middle at the start of your turn to get 40 coins and damage the enemy base by 15. If both players are inside, only a Tank can hold it.
- Everything is played with the mouse.

## Units

| Unit   | HP | Attack | Move | Range | Cost |
| ------ | -- | ------ | ---- | ----- | ---- |
| Melee  | 50 | 25     | 2    | 1     | 100  |
| Ranged | 35 | 25     | 2    | 3     | 120  |
| Tank   | 70 | 20     | 2    | 1     | 150  |

A strong attack does 1.5 times the damage, a weak one does 0.6 times. You can have up to 6 units.

## Coins

Each player starts with 200 coins and gets 60 every turn from their second turn. This goes up by 10 every 5 turns. A kill gives a quarter of that unit's cost.

## Run it

Open the project in Godot 4.7 and press F5. The web version is exported with the "Web" preset.

## Tests

The scenes in `scenes/` that end in `Test` or `_test` are small tests. Open one, press F6 and read the Output panel.

## Folders

- `scenes/` game and test scenes
- `scripts/` GDScript code, the main game rules are in `game_flow.gd`
- `assets/` art, sounds and fonts

## Team Noob

| Who                    | Role             |
| ---------------------- | ---------------- |
| Vu Cong Bui            | Team Lead        |
| Chakma Dev             | Programming Lead |
| Christopher Toutsaint  | Media Lead       |
| Thi Thuy Vi Nguyen     | Document Lead    |

Sponsors: Michael Vance and Michael Barclay

## Credits

- Made with Godot Engine 4 (MIT licence)
- Art: Tiny Swords and Tiny Swords (Enemy Pack) by Pixel Frog, https://pixelfrog-assets.itch.io/tiny-swords
- Font: MedievalSharp by Wojciech Kalinowski (SIL Open Font License)
- Music and sound effects: Pixabay
