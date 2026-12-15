# Empyrean upgrade priorities by character

Updated December 14, 2026, for four jobs per character, including the new SCH/MNK starter profiles and your existing RUN profile.

## The short answer

| Character      | First event seal targets      | First actual reforged +2 targets |
| -------------- | ----------------------------- | -------------------------------- |
| **Taylormade** | SCH hands, SCH head, BRD head | BLU hands, SCH head, BLU body   |
| **Socoxak**    | RDM body, SAM body, RDM hands | SAM body, RDM body, RUN legs    |
| **Kickstart**  | WHM legs, COR hands, MNK body | WHM legs, WHM head, MNK legs    |

**If time is really limited: secure the first three event targets on each character, then expand to five.** Do not chase complete sets before covering those missing capabilities.

The two columns differ deliberately. Several crucial effects are already available at 109 or reforged +1; getting those cheaply can matter more than rushing one item to +2.

## Important distinction: what I-Seals actually do

- **Kupon I-Seal covers the Abyssea seal stage, not a finished reforged +2 item.** One coupon supplies one armor slot's seals: eight for head/hands/legs/feet, ten for body. See [the coupon reference](https://web.archive.org/web/20260907080531/https://www.bg-wiki.com/ffxi/Kupon_I-Seal).
- The target in this document is **item level 119 Empyrean +2**, not the old level-80s Abyssea +2. The route is Abyssea +1 -> reforged 109 -> reforged 119 +1 -> reforged 119 +2. Abyssea +2 is optional; skipping it increases the Rem's Tales needed for 109. See [the progression reference](https://web.archive.org/web/20261023234648/https://www.bg-wiki.com/ffxi/Reforged_Empyrean_Armor).
- **GEO's Azimuth and RUN's Erilaz armor need no I-Seals.** Their 109 acquisition is separate from Abyssea; pursue them outside the seal queue. See [the GEO/RUN exception](https://web.archive.org/web/20260616040657/https://www.bg-wiki.com/ffxi/Empyrean_Armor).
- The normal, non-discounted 119 +1 -> +2 upgrade is **10,000 gallimaufry and one Ra'Kaznar sapphire per piece**, separate from earlier materials. You must also unlock the job's upgrades by entering Sortie on that job. Sources: [upgrade table](https://web.archive.org/web/20261211181523/https://www.bg-wiki.com/ffxi/Category:Reforged_Empyrean_Armor_%2B2), [official Sortie/reforging introduction](https://forum.square-enix.com/ffxi/threads/59789).
- Coupons stack to 99 and are not sendable, according to [the coupon reference](https://web.archive.org/web/20260907080531/https://www.bg-wiki.com/ffxi/Kupon_I-Seal). Budget them per character. The reference recommends stocking up, but I have not independently verified expiry or redemption availability outside a campaign.
- **The current campaign's end date is not verified here.** This is an upgrade plan, not confirmation of an active campaign or a particular deadline.

### How I ranked things

I assumed you use all four jobs on each character reasonably often. I prioritized missing capabilities, practical casting/TP upgrades, and survival over collecting matching sets. For SCH and MNK, the starter profiles use equipment already configured on that character's other jobs; no Empyrean ownership is assumed.

**The files show configured equipment, not your complete inventory.** An unlisted piece is unconfirmed, not necessarily unowned. Check storage before spending coupons. Item links in the ranking tables point to the bundled game-client descriptions used to check their visible stats.

## Taylormade - BRD / BLU / WAR / SCH

### Event acquisition order

1. **Arbatel Bracers - SCH hands:** establish the Perpetuance swap for long-duration enhancing magic. Reforged +1 already supplies Perpetuance +55%.
2. **Arbatel Bonnet - SCH head:** establish Regen potency. Reforged +1 already supplies +15%; +2 supplies +20%.
3. **Fili Calot - BRD head:** fill the missing Madrigal slot. 109/+1 already supplies Madrigal +1.
4. **Boii Cuisses - WAR legs:** establish the Fencer piece. Reforged +1 already supplies Fencer +2.
5. **Hashishin Bazubands - BLU hands:** establish the Blue Magic recast piece.

Next, cover BLU body and feet, then remaining unconfirmed pieces in the +2 table's order. SCH hands are a high-priority acquisition but not an equally urgent +2 purchase: +1 already delivers most of the listed Perpetuance enhancement.

**No new seals needed for these five:** Fili Hongreline, Fili Manchettes +1, Fili Rhingrave +1, Fili Cothurnes +1, and Boii Lorica +1. They already appear at reforged tiers in [your BRD profile](addons/GearSwap/data/Taylormade/BRD.lua#L55) and [your WAR profile](addons/GearSwap/data/Taylormade/WAR.lua#L55).

### Actual +2 spending order

**1-5: shortlist. 6-10: next. 11-20: lower urgency.**

| Rank   | Target                                                     | Job / slot | Why it ranks here for your current setup                                                                                            | New seals? |
| ------ | ---------------------------------------------------------- | ---------- | ----------------------------------------------------------------------------------------------------------------------------------- | ---------- |
| **1**  | [Hashishin Bazubands +2](res/item_descriptions.lua#L19299) | BLU hands  | Blue recast -15%, magic attack +52, DT -9%. Casting throughput and protection your Jhakri nuke hands lack.                          | If unowned |
| **2**  | [Arbatel Bonnet +2](res/item_descriptions.lua#L19169)     | SCH head   | Regen potency +20%, enhancing skill +19, DT -9%. Adds a core support benefit absent from your starter Regen set. +1 already gives +15%. | If unowned |
| **3**  | [Hashishin Mintan +2](res/item_descriptions.lua#L19232)    | BLU body   | Blue casting time -15%, magic attack +49, DT -12%. A substantial casting/survival upgrade for your AoE setup.                       | If unowned |
| **4**  | [Arbatel Loafers +2](res/item_descriptions.lua#L19437)    | SCH feet   | Elemental skill +28, magic burst damage II +4, Klimaform +20. A dedicated burst/weather-casting upgrade over your starter Jhakri feet. | If unowned |
| **5**  | [Hashishin Basmak +2](res/item_descriptions.lua#L19433)    | BLU feet   | Magic attack +50, magic burst damage +10, Burst Affinity +18. Particularly attractive over your Jhakri feet.                        | If unowned |
| **6**  | [Boii Cuisses +2](res/item_descriptions.lua#L19351)        | WAR legs   | Fencer +3, DA +7%, physical damage limit +7%. Fits sword/shield, but check Fencer caps and whether attack support makes PDL useful. | If unowned |
| **7**  | [Hashishin Tayt +2](res/item_descriptions.lua#L19366)      | BLU legs   | Blue skill +28, magic attack +48, DT -11%. Skill-dependent spell utility and safer casting.                                         | If unowned |
| **8**  | [Arbatel Bracers +2](res/item_descriptions.lua#L19303)    | SCH hands  | Perpetuance +60%, Immanence +12%, magic burst damage +10. Get the swap early, but +1 already has Perpetuance +55% and Immanence +11%. | If unowned |
| **9**  | [Fili Hongreline +2](res/item_descriptions.lua#L19226)     | BRD body   | Your current body is 109: duration rises from 11% to 13%. +1 already gives 12%, a sensible cheaper stopping point.                  | **No**     |
| **10** | [Fili Calot +2](res/item_descriptions.lua#L19159)          | BRD head   | Missing Madrigal coverage, song casting time -15%, DT -10%. Get lower-tier utility early; +2 is not another Madrigal potency tier.  | If unowned |
| **11** | [Hashishin Kavuk +2](res/item_descriptions.lua#L19165)     | BLU head   | Sword skill +25 and WSD +8% add a WS option; magic attack +46 adds flexibility. Nyame augments can change its value.                | If unowned |
| **12** | [Arbatel Pants +2](res/item_descriptions.lua#L19370)      | SCH legs   | Enfeebling skill +23, Grimoire magic accuracy +31, DT -11%. An accuracy/enfeebling project, not an automatic replacement for burst legs. | If unowned |
| **13** | [Boii Mufflers +2](res/item_descriptions.lua#L19284)       | WAR hands  | WSD +8% and Restraint +120. A specialized option, not an automatic replacement for your Sakpata hands in every situation.           | If unowned |
| **14** | [Arbatel Gown +2](res/item_descriptions.lua#L19236)       | SCH body   | Refresh +3, magic attack +54, DT -12%. A safer casting/Refresh body; do not assume it increases the Refresh rate over Jhakri Robe +2. | If unowned |
| **15** | [Boii Mask +2](res/item_descriptions.lua#L19150)           | WAR head   | DT -10%, DA +6%. A hybrid option, but Sakpata already covers defense and Flamma offers a different offensive mix.                   | If unowned |
| **16** | [Fili Manchettes +2](res/item_descriptions.lua#L19293)     | BRD hands  | DT -10% and stronger skills/accuracy while singing. **March stays +1**, which your current +1 hands already provide.                | **No**     |
| **17** | [Fili Cothurnes +2](res/item_descriptions.lua#L19427)      | BRD feet   | Adds Fast Cast +10%. Scherzo +1 and movement speed +18% are already on your existing reforged +1 feet.                              | **No**     |
| **18** | [Boii Lorica +2](res/item_descriptions.lua#L19217)         | WAR body   | DT -13% and Store TP +10 are useful, but Blood Rage duration only rises from your existing +34 to +36 seconds.                      | **No**     |
| **19** | [Fili Rhingrave +2](res/item_descriptions.lua#L19360)      | BRD legs   | DT -12% improves singing safety. **Ballad stays +1**; your current +1 legs already supply that direct potency benefit.              | **No**     |
| **20** | [Boii Calligae +2](res/item_descriptions.lua#L19418)       | WAR feet   | Critical damage +12%, Retaliation +28, DT -9%. Lower priority for your configured Savage Blade focus.                               | If unowned |

**Why BLU and SCH lead:** BLU's current nuking set is predominantly Jhakri +2, and the new SCH profile lacks Arbatel's job-specific support/burst benefits. WAR already has Sakpata and BRD already has most key Empyrean song pieces. This reflects your starting point, not a universal job ranking.

**Adjustments / gotchas**

- **Fili +2 does not turn its song bonuses into +2.** Its Madrigal, Minuet, March, Ballad, and Scherzo bonuses remain +1 at this armor tier.
- If you cannot use the extra Fencer/PDL effectively, move BLU legs ahead of Boii Cuisses. Do not treat PDL as an unconditional damage increase.
- Do not replace every Jhakri piece blindly: spell type, INT, magic attack, accuracy, and defense still matter.
- Your [WAR profile defaults to defensive mode](addons/GearSwap/data/Taylormade/WAR.lua#L98), bypassing most ability/WS armor swaps. New pieces need deliberate set integration.
- For SCH support, secure hands/head at a usable lower tier before prioritizing burst feet. If SCH is mostly a Regen/buff job, move its hands ahead of the offensive +2 projects.
- Arbatel **head** supplies Regen potency; its legs do not list Regen duration. Add acquired pieces to the appropriate Regen, Perpetuance-enhancing, or elemental midcast sets rather than wearing the whole set.

Current-state sources: [BLU casting sets](addons/GearSwap/data/Taylormade/BLU.lua#L61), [WAR TP/WS sets](addons/GearSwap/data/Taylormade/WAR.lua#L7), [BRD song sets](addons/GearSwap/data/Taylormade/BRD.lua#L55). Comparison tooltips: [Fili 109 body](res/item_descriptions.lua#L21613), [Fili +1 body](res/item_descriptions.lua#L21614), [Fili +1 hands](res/item_descriptions.lua#L21768), [Fili +1 legs](res/item_descriptions.lua#L21951), [Fili +1 feet](res/item_descriptions.lua#L22123), [Boii +1 body](res/item_descriptions.lua#L21596).

New-job sources: [SCH starter sets](addons/GearSwap/data/Taylormade/SCH.lua), [Arbatel +1 head](res/item_descriptions.lua#L21476), [Arbatel +1 hands](res/item_descriptions.lua#L21788), [Arbatel +1 feet](res/item_descriptions.lua#L22143).

## Socoxak - GEO / RDM / SAM / RUN

### Event acquisition order

1. **Lethargy Sayon - RDM body:** enfeebling potency missing from your generic body.
2. **Kasuga Domaru - SAM body:** core TP project replacing an older relic +1 body.
3. **Lethargy Gantherots - RDM hands:** enfeebling skill and Saboteur support.
4. **Kasuga Haidate - SAM legs:** Hasso/Store TP project; plan the haste adjustment below.
5. **Lethargy Houseaux - RDM feet:** enhancing duration; reforged +1 already provides +30%.

**Neither GEO nor RUN belongs in this seal queue.** Get Azimuth head/feet and Erilaz legs separately rather than letting the event distract you from them.

### Actual +2 spending order

| Rank   | Target                                                     | Job / slot | Why it ranks here for your current setup                                                                                              | New seals?   |
| ------ | ---------------------------------------------------------- | ---------- | ------------------------------------------------------------------------------------------------------------------------------------- | ------------ |
| **1**  | [Kasuga Domaru +2](res/item_descriptions.lua#L19228)       | SAM body   | Store TP +13, Zanshin +14, DT -13%. A major practical upgrade over your currently equipped Sakonji Domaru +1.                         | If unowned   |
| **2**  | [Lethargy Sayon +2](res/item_descriptions.lua#L19221)      | RDM body   | Enfeebling effect +16 and DT -13%. Adds job-specific debuff potency your Egbesu body does not provide.                                | If unowned   |
| **3**  | [Erilaz Leg Guards +2](res/item_descriptions.lua#L19372)  | RUN legs   | Inquartata +3, enmity +12, DT -12%. Adds a job-specific parrying benefit to your otherwise generic Nyame tanking baseline.             | **Not used** |
| **4**  | [Azimuth Hood +2](res/item_descriptions.lua#L19170)        | GEO head   | Geomancy skill +20, luopan Regen +4, player DT -11%. Your casting set lacks a dedicated Geomancy-skill head.                          | **Not used** |
| **5**  | [Lethargy Gantherots +2](res/item_descriptions.lua#L19288) | RDM hands  | Enfeebling skill +24, Saboteur +13, DT -10%. A strong specialized alternative to generic enfeebling hands.                            | If unowned   |
| **6**  | [Kasuga Haidate +2](res/item_descriptions.lua#L19362)      | SAM legs   | Store TP +10, Hasso haste +3%, DT -10%. Valuable TP armor, **but preserve the equipment-haste cap when swapping it in**.              | If unowned   |
| **7**  | [Erilaz Greaves +2](res/item_descriptions.lua#L19439)     | RUN feet   | DT -10%, all elemental resistances +30, enmity +7. A defensive/resistance option, not an automatic win over Nyame in every encounter. | **Not used** |
| **8**  | [Lethargy Houseaux +2](res/item_descriptions.lua#L19422)   | RDM feet   | Enhancing duration +35%, skill +30, WSD +8%. Broad utility; +1 already gives duration +30%, so secure that benefit before rushing +2. | If unowned   |
| **9**  | [Azimuth Gaiters +2](res/item_descriptions.lua#L19438)     | GEO feet   | Indicolure duration +25 and DT -10%. Your Indi set lacks dedicated duration feet; +1 already supplies duration +20.                   | **Not used** |
| **10** | [Erilaz Galea +2](res/item_descriptions.lua#L19171)       | RUN head   | Enhancing duration +20%, interruption reduction 15%, Refresh potency +3. A buff-casting swap; +1 already supplies duration +15%.      | **Not used** |
| **11** | [Kasuga Kabuto +2](res/item_descriptions.lua#L19161)       | SAM head   | Store TP +11, DT -9%. A useful TP/hybrid alternative to Flamma, not a guaranteed pure-DPS win in every build.                         | If unowned   |
| **12** | [Erilaz Gauntlets +2](res/item_descriptions.lua#L19305)   | RUN hands  | DT -10%, great sword skill +33, resistance to all status ailments +7. A hybrid/resist alternative to generic Nyame hands.             | **Not used** |
| **13** | [Azimuth Coat +2](res/item_descriptions.lua#L19237)        | GEO body   | Magic attack +54 and magic burst damage II +4. More relevant once GEO nuking/bursting is routine.                                     | **Not used** |
| **14** | [Azimuth Tights +2](res/item_descriptions.lua#L19371)      | GEO legs   | Magic attack +53, magic burst damage +10, high magic evasion. A useful project for your current burst set.                            | **Not used** |
| **15** | [Kasuga Kote +2](res/item_descriptions.lua#L19295)         | SAM hands  | WSD +8% and Sekkanoki TP-bonus utility. A specialized WS swap, not a blanket replacement for your Wakido TP hands.                    | If unowned   |
| **16** | [Lethargy Fuseau +2](res/item_descriptions.lua#L19355)     | RDM legs   | Refresh potency +3 and magic burst damage +10. Raise this if you regularly maintain Refresh on the group.                             | If unowned   |
| **17** | [Erilaz Surcoat +2](res/item_descriptions.lua#L19238)     | RUN body   | Enmity retention +13, Fast Cast +10%, physical-damage-to-MP conversion 7%. A specialist swap; +1 already has retention +12.            | **Not used** |
| **18** | [Azimuth Gloves +2](res/item_descriptions.lua#L19304)      | GEO hands  | Enfeebling skill +23 and player DT -11%. These are **not** Geomancy-skill gloves; keep the appropriate Geomancy Mitaines swap.        | **Not used** |
| **19** | [Lethargy Chappel +2](res/item_descriptions.lua#L19154)    | RDM head   | Enfeebling casting time -16%, DT -9%, casting stats. Your Null Masque already covers substantial accuracy/MND/DT utility.             | If unowned   |
| **20** | [Kasuga Sune-ate +2](res/item_descriptions.lua#L19429)     | SAM feet   | Sengikori +12 and physical damage limit +7%. Specialized finishing work after core TP and support pieces.                             | If unowned   |

**Adjustments / gotchas**

- If GEO is your main support job, move **Azimuth Hood and Gaiters** ahead of SAM projects. The hood's extra skill matters most if you still need it for your skill target; +1 already supplies Geomancy skill +15.
- **SAM haste trap:** your listed TP armor/accessories total 26% displayed equipment haste. Replacing Hiza. Hizayoroi +2's 9% with Kasuga Haidate +2's 5% drops that to **22%**, before other changes. Rebuild the set to maintain the cap rather than assuming Hasso fixes it.
- RDM duration gear needs an enhancing midcast set. Your [current RDM handlers](addons/GearSwap/data/Socoxak/RDM.lua#L96) handle enfeebles and nukes, not a dedicated enhancing-duration swap. Add a specific Refresh swap for the legs, too.
- Azimuth Hood's DT is **for the player**, not luopan DT. Its explicitly listed luopan benefit is Regen; using that requires a deliberate luopan-maintenance setup.
- If RUN is now your main tank, move **Erilaz Leg Guards** to the front of the +2 list. Acquire a lower-tier Galea separately for buff duration without spending a coupon.
- Erilaz head/body do **not** list ordinary DT reduction. Recalculate the entire tanking set before replacing Nyame; use the head for enhancing and the body for deliberate enmity/casting purposes.

Current-state sources: [SAM TP sets](addons/GearSwap/data/Socoxak/SAM.lua#L7), [RDM casting sets](addons/GearSwap/data/Socoxak/RDM.lua#L60), [GEO Indi/Geo sets](addons/GearSwap/data/Socoxak/GEO.lua#L60). Comparisons: [Azimuth +1 head](res/item_descriptions.lua#L21478), [Azimuth +1 feet](res/item_descriptions.lua#L22145), [Lethargy +1 feet](res/item_descriptions.lua#L22113). Haste inputs: [Flamma head](res/item_descriptions.lua#L20547), [Sakonji body](res/item_descriptions.lua#L21520), [Wakido hands](res/item_descriptions.lua#L19250), [Hizamaru legs](res/item_descriptions.lua#L20833), [Flamma feet](res/item_descriptions.lua#L20898), [Swift Belt](res/item_descriptions.lua#L12976).

New-job sources: [RUN sets](addons/GearSwap/data/Socoxak/RUN.lua), [Erilaz +1 legs](res/item_descriptions.lua#L21975), [Erilaz +1 head](res/item_descriptions.lua#L21480), [Erilaz +1 body](res/item_descriptions.lua#L21638).

## Kickstart - COR / PLD / WHM / MNK

### Event acquisition order

1. **Ebers Pantaloons - WHM legs:** the missing Cure-to-MP refund piece.
2. **Chasseur's Gants - COR hands:** get roll duration inexpensively; reforged +1 already gives +50 seconds.
3. **Bhikku Cyclas - MNK body:** establish the Impetus swap; reforged +1 already has the named enhancement.
4. **Ebers Cap - WHM head:** supplies Cure potency your current healing head lacks.
5. **Bhikku Hose - MNK legs:** prepare the kick/Store TP hybrid upgrade, with DT added at +2.

If you cannot do more than two projects, **WHM legs plus COR hands** cover two particularly useful missing capabilities. Their lower tiers are already worthwhile.

Next, cover WHM body and PLD hands, then remaining unconfirmed pieces in the +2 table's order.

### Actual +2 spending order

| Rank   | Target                                                       | Job / slot | Why it ranks here for your current setup                                                                                                 | New seals? |
| ------ | ------------------------------------------------------------ | ---------- | ---------------------------------------------------------------------------------------------------------------------------------------- | ---------- |
| **1**  | [Ebers Pantaloons +2](res/item_descriptions.lua#L19353)      | WHM legs   | Converts 7% of Cure amount to MP, DT -12%. Your Nyame cure legs lack that refund. **+1 already refunds 6%.**                             | If unowned |
| **2**  | [Ebers Cap +2](res/item_descriptions.lua#L19152)             | WHM head   | Cure potency +19%, Fast Cast +10%. Your healing head is Inyanga, and the listed cure set is short on potency gear.                       | If unowned |
| **3**  | [Bhikku Hose +2](res/item_descriptions.lua#L19352)          | MNK legs   | Kick Attacks +25, Store TP +9, DT -13%. A substantial offensive/hybrid alternative to the starter profile's plain Nyame legs.            | If unowned |
| **4**  | [Ebers Bliaut +2](res/item_descriptions.lua#L19219)          | WHM body   | Afflatus Solace +16 improves Solace's Cure Stoneskin benefit, not ordinary Cure potency. **+1 already supplies Solace +14.**             | If unowned |
| **5**  | [Chasseur's Gants +2](res/item_descriptions.lua#L19300)      | COR hands  | Roll duration +55 seconds, WSD +8%. Your rolling set currently swaps rings only. **+1 already provides +50 seconds**, so get that first. | If unowned |
| **6**  | [Bhikku Cyclas +2](res/item_descriptions.lua#L19218)        | MNK body   | Augments Impetus, Martial Arts +7, WSD +8%. Get the Impetus swap early at +1; upgrade after core healing/TP needs. No listed DT.          | If unowned |
| **7**  | [Chevalier's Gauntlets +2](res/item_descriptions.lua#L19290) | PLD hands  | Shield Defense Bonus +4, DT -10%. A job-specific blocking option to add alongside your existing Sakpata setup.                           | If unowned |
| **8**  | [Chevalier's Cuisses +2](res/item_descriptions.lua#L19357)   | PLD legs   | DT -12% and improved enmity retention while taking damage. Keep Sakpata legs as the separate Phalanx-received swap.                      | If unowned |
| **9**  | [Ebers Duckbills +2](res/item_descriptions.lua#L19420)       | WHM feet   | Enhancing skill +30, Auspice +17, DT -10%. Expands support utility beyond your current generic enhancing set.                            | If unowned |
| **10** | [Bhikku Gaiters +2](res/item_descriptions.lua#L19419)       | MNK feet   | Kick attack +60, Footwork +13%, DT -9%. A kick/Footwork project after the core MNK legs and Impetus body.                                | If unowned |
| **11** | [Chevalier's Armet +2](res/item_descriptions.lua#L19156)     | PLD head   | Shield skill +13, physical-damage-to-MP conversion 7%, DT -10%. Useful options, though Sakpata already gives a strong baseline.          | If unowned |
| **12** | [Bhikku Crown +2](res/item_descriptions.lua#L19151)         | MNK head   | Subtle Blow +13, DT -10%, Perfect Counter attack +30. A defensive/low-TP-feed option rather than an automatic DPS win over Mummu.        | If unowned |
| **13** | [Chevalier's Cuirass +2](res/item_descriptions.lua#L19223)   | PLD body   | Enmity-based damage mitigation and interruption reduction 15%. A specialized tanking/SIRD option; evaluate the complete defensive set.   | If unowned |
| **14** | [Ebers Mitts +2](res/item_descriptions.lua#L19286)           | WHM hands  | Divine Caress +4, Regen duration +24, DT -10%. Specialist support utility after primary cure upgrades.                                   | If unowned |
| **15** | [Chevalier's Sabatons +2](res/item_descriptions.lua#L19424)  | PLD feet   | Fast Cast +10%, enmity +13, Divine Emblem +18. More specialized than the earlier shield/retention upgrades.                              | If unowned |
| **16** | [Chasseur's Culottes +2](res/item_descriptions.lua#L19367)   | COR legs   | Store TP +11, Snapshot +8, DT -11%. A TP/ranged-precast option, **not a dedicated magical-WS upgrade**.                                  | If unowned |
| **17** | [Chasseur's Frac +2](res/item_descriptions.lua#L19233)       | COR body   | Triple Shot +13%, Tactician's Roll enhancement, DT -12%. Raise it for regular ranged play or Tactician's use.                            | If unowned |
| **18** | [Chasseur's Bottes +2](res/item_descriptions.lua#L19434)     | COR feet   | Quick Draw +28, magic attack +45. Raise this for regular Quick Draw use; your current file lacks that equipment branch.                  | If unowned |
| **19** | [Bhikku Gloves +2](res/item_descriptions.lua#L19285)        | MNK hands  | Hand-to-hand skill +16 and physical damage limit +7%. Raise this only when attack support lets you exploit PDL; no listed DT.            | If unowned |
| **20** | [Chasseur's Tricorne +2](res/item_descriptions.lua#L19166)   | COR head   | Rapid Shot +16, DT -9%, Blitzer's Roll enhancement. Lower urgency for your current melee/roll-focused configuration.                     | If unowned |

**Adjustments / gotchas**

- WHM leads because its current file lacks the Empyrean healing tools, while PLD already has full Sakpata. If PLD is your main bottleneck, move its hands/legs ahead of the third and fourth +2 projects.
- Do not conflate Ebers' **Cure MP refund** with its **Solace Cure Stoneskin** effect, or assume these descriptions promise the same benefits for every Curaga/Cura spell.
- COR hands improve **roll duration**, not universal roll potency. The jump from +1 to +2 adds only five seconds of that duration.
- New COR pieces need the appropriate roll/shot/ranged sets. Your [current COR precast handler](addons/GearSwap/data/Kickstart/COR.lua#L88) only equips rolling gear and a generic WS set.
- No recommendation assumes a Nyame augment path/rank. If yours is well-augmented Path B, reassess WSD-based purchases rather than assuming an 8% WSD piece wins.
- For MNK-heavy play, move Bhikku legs/body ahead of the WHM projects once WHM's basic +1 healing tools are secured. The body is an **Impetus-specific** project, not a safe full-time replacement for defensive Nyame.
- Recheck equipment haste, DT, and Martial Arts against your actual hand-to-hand weapon and support. More Martial Arts is not automatically better in every delay-capped setup.

Current-state sources: [WHM cure sets](addons/GearSwap/data/Kickstart/WHM.lua#L58), [COR rolling set](addons/GearSwap/data/Kickstart/COR.lua#L49), [PLD defensive/Phalanx sets](addons/GearSwap/data/Kickstart/PLD.lua#L7). Comparisons: [Ebers +1 legs](res/item_descriptions.lua#L21937), [Ebers +1 body](res/item_descriptions.lua#L21600), [Chasseur +1 hands](res/item_descriptions.lua#L21782).

New-job sources: [MNK starter sets](addons/GearSwap/data/Kickstart/MNK.lua), [Bhikku +1 body](res/item_descriptions.lua#L21598), [Bhikku +1 legs](res/item_descriptions.lua#L21935).

## New starter profile controls

- **[Taylormade SCH](addons/GearSwap/data/Taylormade/SCH.lua):** `gs c idle` toggles defensive/Refresh idle sets; `gs c mb` toggles persistent burst mode. `gs c set MagicBurstMode On`, `Off`, or `Single` selects persistent, disabled, or one-shot burst mode.
- **[Kickstart MNK](addons/GearSwap/data/Kickstart/MNK.lua):** `gs c dt` toggles hybrid/full-Nyame engaged sets.
- Both leave **main/sub weapons manual**, like [your RUN profile](addons/GearSwap/data/Socoxak/RUN.lua). MNK also leaves **range/ammo/neck** manual because no appropriate owned replacements were established from the other profiles.
- These are conservative starter sets, not finished best-in-slot builds. They do not automatically use job abilities or assume you own the recommended Empyrean pieces. Add newly acquired armor to the relevant sets before expecting it to be used.

## Budget and stopping points

1. **Check actual inventory/storage first.** Cross off any piece already at Abyssea +1/+2 or reforged before spending its coupon.
2. **Use the event queues for early acquisition**, not the +2 tables blindly. Useful lower-tier effects can improve several jobs before you spend any Sortie currency.
3. **Start actual +2 upgrades with the first three per character.** At normal upgrade prices, that is 30,000 gallimaufry and three sapphires per character, excluding earlier stages.
4. **Expand to five after those are usable in your sets.** Five pieces cost 50,000 gallimaufry and five sapphires per character, excluding earlier stages.
5. **Sapphire purchase costs are additional** if you buy them instead of receiving drops. Those totals assume you already have the sapphires.
6. **Do not complete matching five-piece sets merely for symmetry.** Stop at a useful breakpoint, then address another missing capability.

Assuming none of the unlisted pieces is already upgraded, your upper-bound coupon demand across these jobs is:

| Character  | Maximum new coupons | Why                                                        |
| ---------- | ------------------- | ---------------------------------------------------------- |
| Taylormade | **15**              | Twenty slots, minus five pieces already at reforged tiers |
| Socoxak    | **10**              | Five RDM and five SAM slots; GEO and RUN use no I-Seals    |
| Kickstart  | **20**              | No Empyrean pieces configured across these four profiles  |
| **Total**  | **45**              | An upper bound, not a recommended minimum farming target  |

## Sources and limits

- **Configured gear/usage:** the twelve GearSwap profiles linked in the character sections. SCH/MNK usage is a starter assumption, not an established play history.
- **Visible stats and item tiers:** bundled [item identities](res/items.lua) and [game-client descriptions](res/item_descriptions.lua). Every ranked item links to its description. Full names are used for readability; GearSwap may use abbreviated names from the identity file.
- **Official progression mechanics:** [August 2022 Sortie/reforging introduction](https://forum.square-enix.com/ffxi/threads/59789).
- **Community progression/exchange details:** the linked BG Wiki snapshots for [coupons](https://web.archive.org/web/20260907080531/https://www.bg-wiki.com/ffxi/Kupon_I-Seal), [109 reforging](https://web.archive.org/web/20261023234648/https://www.bg-wiki.com/ffxi/Reforged_Empyrean_Armor), [+1 reforging](https://web.archive.org/web/20261105224613/https://www.bg-wiki.com/ffxi/Category:Reforged_Empyrean_Armor_%2B1), [+2 reforging](https://web.archive.org/web/20261211181523/https://www.bg-wiki.com/ffxi/Category:Reforged_Empyrean_Armor_%2B2), and [Sortie](https://web.archive.org/web/20261025211334/https://www.bg-wiki.com/ffxi/Sortie). Archived copies were used because direct access was unreliable.
- **Limits:** rankings are judgment from your configured equipment, not damage simulations or an inventory audit. Campaign dates, your access/unlocks, job points, and Nyame augments are not established by the profiles. Preserve capped haste/DT and useful magic evasion when rebuilding sets; new Empyrean pieces are not automatic full-time replacements for Sakpata/Nyame.

Added SCH and MNK starter profiles; the existing RUN and other job profiles are unchanged.
