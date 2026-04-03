

<div align="center">

![banner|690x219](upload://nq11P0GOuaPBLDN2hOmsJk2gXrm.png)

[![btn-github|200x60](upload://qT83jv2IZeigjfHccOrriqYwODJ.png)](https://github.com/boshyxd/coolTransitions) [![btn-npm|200x60](upload://nRnkH3CyrXCRElB42XoMY8VUkIx.png)](https://www.npmjs.com/package/@boshyxd/cool-transitions) [![btn-creatorstore|200x60](upload://rRErOX23RUohR9RojnwFJQ4svOt.png)](https://create.roblox.com/store/asset/72542297171787/coolTransitions)

[:star: Star on GitHub for updates](https://github.com/boshyxd/coolTransitions)

</div>

---

Hey everyone,

I made an open-source library for procedural screen transitions. It currently comes with 14 pre-made effects.

I kept running into the same thing across projects: needing a clean transition between scenes or menus, and either writing something janky from scratch every time or settling on a basic fade. So I packaged everything up into one module.

![2026-04-03 12-10-12|video](upload://cqF6UnjDA019jyXO1CSGnNOJe9q.mp4)

---

## Effects

![effects-strip|690x193, 100%](upload://4qSVtv6hhH2wqcjGXhVLZjhIcMK.png)

14 transition types across three categories:

**Grid patterns**: Hexagon, Triangle, Tiles, Polka Dots, Blinds, Checkerboard, Random Tiles
**Shapes**: Fade, Iris, Diamond, Box
**Wipes**: Linear Wipe, Split, Cross Wipe

Each grid effect supports wave propagation from different origins (Center, TopLeft, BottomRight), so you get a lot of variety from the same effect just by changing where the wave starts.

---

## How to use

### Luau

Grab the module from the [Creator Store](https://create.roblox.com/store/asset/72542297171787/coolTransitions) and drop it into ReplicatedStorage.

```lua
local coolTransitions = require(game.ReplicatedStorage.coolTransitions)
local TransitionManager = coolTransitions.TransitionManager

local manager = TransitionManager.new(playerGui)

-- single transition
manager:Play("In", 1, "Center", "Hexagon")

-- in-out with midpoint
manager:PlayInOut(2, function()
    -- load your next scene here
end, "Center", "Iris", 0.5)
```

`Play()` yields the calling thread, so wrap in `task.spawn()` if you don't want to block. `IsPlaying()` to check state. `Destroy()` to clean up.

### roblox-ts

```bash
npm i @boshyxd/cool-transitions
```

```ts
import { TransitionManager, TransitionType, TransitionDirection, TransitionWaveOrigin } from "@boshyxd/cool-transitions";

const transitions = new TransitionManager(playerGui);

transitions.play(
    TransitionDirection.In,
    1,
    TransitionWaveOrigin.Center,
    TransitionType.Hexagon
);
```

For scene changes, `playInOut` handles the full in-then-out cycle with a midpoint callback:

```ts
transitions.playInOut(2, () => {
    // load your next scene here
}, TransitionWaveOrigin.Center, TransitionType.Iris);
```

---

## Configuration

```lua
local manager = TransitionManager.new(playerGui, {
    color = Color3.new(0, 0, 0),  -- overlay color (default: dark gray)
    displayOrder = 99,             -- GUI layer order
})
```

---

MIT licensed, use it however you want. If you have ideas for new effects or run into issues, let me know here or open an issue on GitHub.

<div align="center">

[@boshy_z](https://www.roblox.com/users/114586446/profile)

</div>
