Author: Balloon(Cerberus)

Roll Tracker, for COR

This addon instantly displays your roll number, it's effect, and whether the roll is lucky or not. (As opposed to the 5 second delay you find with the chatlog. 

If you have rolled a lucky roll, it will prompt you and stop the first Double Up attempt; repeat Double Up to continue, or type `//rolltracker autostop` to disable the autostopper. GearSwap normally intercepts job abilities before RollTracker can stop them. The Taylormade COR GearSwap profile supports this by receiving the lucky-roll signal from RollTracker and canceling the first Double Up in precast. Other GearSwap profiles need equivalent integration.

To have the Lucky and Unlucky numbers of a roll displayed once per roll type //rolltracker luckyinfo

For automatic Double Up, RollTracker uses Snake Eye when the total is one
below the lucky number, or is 9 or 10. It checks that Snake Eye took effect
before doubling. If Snake Eye is unavailable, it keeps 9 or 10; for lower
rolls, the usual Double Up rules still apply.

Enjoy.
