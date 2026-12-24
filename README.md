# SilmarilEB2

Gives [Silmaril](https://github.com/Mirdain/Silmaril)'s Sortie box and party box the look of
[EnemyBar2](https://github.com/linktri3363/EnemyBar2). Silmaril is by Mirdain and is not included here.

## Install

1. Clone this repo into `Windower\addons\SilmarilEB2`.
2. In game, type `//lua load SilmarilEB2`.

The addon adds a short hook to the end of `Silmaril\Silmaril.lua` (saving the original as
`Silmaril.lua.bak`), reloads Silmaril, then unloads itself.

## After a Silmaril update

If the old look comes back, type `//lua load SilmarilEB2` again. To have it checked at every start,
add `lua load SilmarilEB2` to `Windower\scripts\init.txt` after the line that loads Silmaril.

## Changing the look

The font, size and colors are at the top of `style.lua`. Type `//lua reload silmaril` to see a change.
The font is Grammara, with Arial as the fallback. 
## Window positions

Drag a box where you want it and it stays there across logins, reloads and restarts, separately for
each character. Changing a box's position in the Silmaril app moves it to the app's new position.
Positions are saved in `Silmaril\data\eb2_positions_<Name>.txt`.

## Uninstall

Delete everything from `-- EB2 style hook` down in `Silmaril.lua`.

## License

MIT. Silmaril itself is by Mirdain, under GPL v2.
