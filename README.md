> [!CAUTION]
> # 🛑 DO NOT CONTACT ME IN GAME ABOUT THIRD-PARTY CONTENT OR ADD-ONS 🛑
> **This means no tells, no party chat, no linkshell chat. Do not bring it up in game at all.**

# SilmarilEB2

Gives [Silmaril](https://github.com/Mirdain/Silmaril)'s Sortie box and party box the look of
[EnemyBar2](https://github.com/linktri3363/EnemyBar2). Silmaril is by Mirdain and is not included here.

## Install

1. Clone this repo into `Windower\addons\SilmarilEB2`.
2. In game, type `//lua load SilmarilEB2`.

The addon adds a short hook to the end of `Silmaril\Silmaril.lua` (saving the original as
`Silmaril.lua.bak`), reloads Silmaril, then unloads itself.

## After a Silmaril update

A Silmaril update can remove the hook, which brings the old look back. To have this checked for you,
add this line to `Windower\scripts\init.txt`, after the line that loads Silmaril:

    lua load SilmarilEB2

The check runs **once each time the game starts**, not constantly. If the hook is missing, the addon
puts it back and reloads Silmaril. If the hook is there, it changes nothing. Either way it then
unloads itself, so it won't show as loaded.

Two cases the startup check doesn't cover:

- **Silmaril updates while you are in game.** The old look appears the next time Silmaril reloads.
  Type `//lua load SilmarilEB2` to fix it right away, or restart the game.
- **An update changes Silmaril's drawing code.** The hook still goes back in, but the look may partly
  break or show an error until `style.lua` is updated. Pull the latest version of this repo, then
  type `//lua reload silmaril`.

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
