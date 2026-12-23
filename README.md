# Beyond the Bond x Draggle-Tail Utils Compat

Unofficial compatibility fix for **Beyond the Bond** and **Draggle-Tail Utils** on
Minecraft 1.21.1 / NeoForge.

## The crash

Both mods `@Redirect` `FaunaBase.isQteActive()` inside `FaunaBase.travelTimed(Vec3)`:

- Beyond the Bond: `beyondthebond.mixins.json:RiderMixin` → `@Redirect::btb$keepFlying`
- Draggle-Tail Utils: `draggletailutils.mixins.json:FaunaBaseMixin` → its `travelTimed` redirect

Mixin only lets one redirect win at a call site. Draggle-Tail Utils claims it first, so
Beyond the Bond's redirect is skipped as a soft conflict
(`@Redirect conflict. Skipping beyondthebond.mixins.json:RiderMixin ...`). Because
`beyondthebond.mixins.json` sets `injectors.defaultRequire: 1`, the skipped injector is
treated as a fatal failure and the game crashes during startup with:

```
Critical injection failure: Redirector btb$keepFlying ... (0/1) succeeded. Scanned 0 target(s)
```

## What this mod does

Ships a shadowed `beyondthebond.mixins.json` at the jar root with one change:
`injectors.defaultRequire` is `0` instead of `1`. The conflict is then logged as a warning
and skipped, and every other mixin from both mods still applies.

The mod id `btb_dtucompatzeo` is deliberate: its name hash
(`(hash ^ (hash >>> 16)) & 0xFFFF == 0`) places it in FML's root-resource bucket 0 so its
shadowed config always wins resource lookup regardless of how many mods are installed.

## Requirements (pinned)

- Minecraft 1.21.1, NeoForge 21.1.x (tested on 21.1.268)
- Book of Dragons 1.4.2
- FAUNA Engine 1.3
- Beyond the Bond **0.1.4**
- Draggle-Tail Utils **2.4.1**

The jar declares `beyondthebond [0.1.4,0.1.5)` and `draggletailutils [2.4.1,2.4.2)` as
required dependencies: FML will refuse to load the pack if either addon is updated. Remove
this jar and re-check for an upstream fix before updating either addon.

## Behaviour note

At the shared call site Draggle-Tail Utils' redirect wins, so during Beyond the Bond's
flight-takeover QTE the dragon's motion stays frozen instead of continuing to fly.
Everything else from both mods is unchanged.

## Install

Drop `beyond-the-bond-draggletail-compat-1.0.0.jar` into the instance/server `mods/` folder alongside both
addon jars. No config or other changes. Client and server both work (single-player packs
need it on the client; dedicated servers need it in the server `mods/` folder).

## Build

```bash
./scripts/build.sh          # builds dist/beyond-the-bond-draggletail-compat-1.0.0.jar with plain JDK 21
```

Tagged pushes (`v*`) build the jar on GitHub Actions and attach it to the GitHub release
with `SHA256SUMS`.

## Credits

Dana3012 (Beyond the Bond), AliceTheKitsune (Draggle-Tail Utils), MrMagister (Book of
Dragons / FAUNA Engine). This project is unofficial and not affiliated with any of them.
The shadowed `beyondthebond.mixins.json` is the upstream config's class list with the
single `defaultRequire` value changed; no mod code is copied.
