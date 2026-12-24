# ROUNDS

A fan-made platform shooter duel, inspired by [ROUNDS](https://landfall.se/rounds) by Landfall. Not affiliated with Landfall.

**Play or install it:** https://repoyoyo.github.io/rounds/

- `game.html` is the whole game.
- `docs/` is the phone app that the address above serves. `./phone.sh` builds it from `game.html` and `phone/`.
- `./build.sh` builds the Mac app, `ROUNDS.app` (run it before `phone.sh`, which takes the icon from it).

## Controllers and versus

VERSUS is for 2 to 4 people at one computer: press shoot on the keyboard, or A on an Xbox controller (Bluetooth or cable), to
join. The left stick moves, the gun always aims itself, RT shoots, A jumps, LT blocks, down slams, Menu pauses, B goes back on the choosing screens; SETTINGS, CONTROLLER changes the buttons. Controllers work everywhere else too.

## Settings and the shop

SETTINGS on the first screen changes the keys of both players, sound, screen shake and how finely the picture is drawn.
SHOP sells hats, skins, bullet trails and knock-out effects for Wobbles, which are earned by playing. They only change looks.
Keys, Wobbles and everything bought are kept on the device (`localStorage`), not in an account.

## Online rooms

One person hosts and gets a 6-letter code; up to 3 others join with it. Everybody waits on the ship, where the outfit and
the color can be changed and there is a chat, until the host starts. Then everybody votes for a map, or for
shuffle (a new map every fight); the winner is used for that whole match. Everybody fights at once and the last one standing gets
the point. With 3 or 4 players the first to 3 rounds wins.

The host's device runs the game, so if the host leaves, the room closes. Devices find each other through two free public
message relays (EMQX and HiveMQ), encrypted with a key made from the room code, then connect directly. If a network blocks
that, the game itself goes through the relay too, which is less smooth. Everybody needs the same version of the game: raise
`VER` in `game.html` when the messages change.
