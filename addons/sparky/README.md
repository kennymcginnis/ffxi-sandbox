# Sparky

Sparky buys selected items with Sparks and sells them to NPC shops. Its default
item is the **Acheron Shield** (item ID `12385`).

## Load the addon

```text
//lua l sparky
```

## Buy items

1. Make sure you have free **inventory** slots and enough Sparks.
2. Stand within 10 yalms of a Sparks NPC: Eternal Flame, Rolandienne,
   Isakoth, or Fhelm Jobeizat. You must not be engaged.
3. Buy a small batch first:

   ```text
   //sparky buy 1
   ```

   Replace `1` with the number of the selected item you want. To buy the
   default batch instead:

   ```text
   //sparky buy
   ```

The default batch buys up to 36 Acheron Shields (2,755 Sparks each), one
Yataghan (687 Sparks), and one Iron Sword (132 Sparks), in that order. The
full batch costs exactly 99,999 Sparks and requires 38 free inventory slots.
With fewer Sparks or slots, Sparky buys what it can in that order. NPC resale
prices vary by shop and fame. Purchases are also subject to the weekly Sparks
spending limit. Wait for transactions to finish before moving away or starting
another command.

## Sell shields

1. Open a regular NPC shop's selling menu, with the shields in your inventory.
2. Sell a single shield first:

   ```text
   //sparky sell 1
   ```

   Replace `1` with the number to sell, or use `//sparky sell` to sell all
   matching shields in your inventory. The addon sends the sale transactions
   automatically; check your inventory and gil afterward.

The default batch also includes a Yataghan and an Iron Sword. Select and sell
each separately with `//sparky item Yataghan` or `//sparky item Iron Sword`,
followed by `//sparky sell 1`. Switch back to Acheron Shield afterward.

## Select another item

The selected item applies to numbered buys and selling; the default batch
does not change it. To switch back to shields, use either:

```text
//sparky item 12385
//sparky item Acheron Shield
```

Names must match the in-game resource name, ignoring case. Selecting an item
does not guarantee Sparky can buy it: purchases only work for items listed in
`option_strings` in `sparky.lua`. The selection resets to Acheron Shield when
the addon reloads.

## Caution

- `//sparky sell` without a number sells every matching item in inventory.
- Avoid `//sparky purge` for this workflow: it can sell many other items from
  the addon's hard-coded list, not just shields.
- If a command does nothing, check the selected item, inventory space, Sparks,
  NPC proximity, and whether the correct shop menu is open.
