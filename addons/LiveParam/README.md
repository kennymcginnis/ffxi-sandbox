# LiveParam

A Windower 4 addon for Final Fantasy XI that shows the stat totals from your equipped gear in a draggable on-screen box. The totals update as you change gear or job.

LiveParam is a live version of [checkparam](https://github.com/Windower/Lua/tree/dev/addons/checkparam), and it reads item stats the same way.

## Install

1. Copy the `LiveParam` folder into `Windower/addons/`.
2. In game, run `//lua load liveparam`.
3. To load it automatically, add `lua load liveparam` to `Windower/scripts/init.txt`.

## What it shows

- Every stat on your gear: item descriptions, augments, and set bonuses (AF, Adhemar, Ayanmo, and others).
- Stats sorted into groups: Attributes, Pet, Songs, Defense, Ranged, Magic, Melee, Recovery, Skills, and Other. Attributes follow the in-game Status screen order. Every other group is sorted A–Z.
- Your job's key stats, highlighted in gold. These always show, even when the value is 0.
- Colors for stats with a known cap:
  - **green** means the stat is exactly at its cap.
  - **red** means the stat is over its cap, so the extra is wasted.
  - **white** means the stat is under its cap.
- Elemental resistances, Unity Ranking bonuses (counted at the top rank), and capped percentages such as `HP+5% (Max. 150)`, which counts as HP+150.

Each job has a hide list that filters out stats the job rarely needs. For example, WAR hides Magic Attack Bonus. The top line of the box shows how many stats are hidden.

GearSwap swaps gear several times while you cast or use a weapon skill. To stop the box flickering through those swaps, LiveParam waits until your gear has stayed the same for 0.5 seconds before it redraws. You can change this with `//lp delay`.

## Commands

Prefix every command with `//lp` (or `//liveparam`).

| Command | Effect |
|---|---|
| `show` / `hide` / `toggle` | Show or hide the box |
| `refresh` | Force a redraw |
| `all` | Switch between every stat on your gear and your job's stat list only |
| `filter` | Turn the job's hide list on or off |
| `hidestat <rule>` | Hide a stat for the current job. A rule can be a stat name, a wildcard such as `magic burst*`, or a whole group such as `group:Pet` |
| `showstat <rule>` | Unhide a stat for the current job. If a group or wildcard rule still hides it, LiveParam adds an exception so that this one stat shows |
| `hidden` | Print the current job's hide list |
| `add <stat>` / `remove <stat>` | Edit the current job's key stats (the gold ones) |
| `list` | Print the current job's key stats |
| `zero` | Show or hide key stats that are 0 |
| `delay <seconds>` | Set how long your gear must stay the same before the box redraws. Use 0 to redraw instantly |
| `size <n>` | Set the font size |

To move the box, drag it.

## Settings

The first time it loads, LiveParam creates `data/settings.xml`. That file holds your job stat lists (`<jobs>`), your hide lists (`<hide>`), and the box's appearance (`<display>`). You can edit it directly.

Hide list rules are separated by `|`:

- `group:Magic` hides a whole group.
- `magic burst*` hides every stat that matches the wildcard.
- `+magic accuracy` keeps a stat that an earlier rule would hide.

## Credits

The stat parsing and the item, set, and cap tables come from checkparam by from20020516 & Kigen and are used under its BSD license. See [LICENSE](LICENSE).
