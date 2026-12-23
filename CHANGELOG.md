# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-12-22

### Added

- Initial **Beyond the Bond x Draggle-Tail Utils Compat** companion for Beyond the Bond 0.1.4 + Draggle-Tail Utils 2.4.1
  on Minecraft 1.21.1 / NeoForge 21.1.x.
- Ships a shadowed `beyondthebond.mixins.json` with `injectors.defaultRequire` changed from
  `1` to `0` (the only difference), so the duplicate `@Redirect` on
  `FaunaBase.isQteActive()` inside `FaunaBase.travelTimed(Vec3)` is skipped as a mixin
  conflict warning instead of throwing a fatal `InjectionError` at startup.
- Mod id `btb_dtucompatzeo` is chosen so its hash places it in FML's root-resource bucket 0,
  guaranteeing its shadowed config wins the resource lookup regardless of mod count.
- Dependencies pinned tightly (`beyondthebond [0.1.4,0.1.5)`, `draggletailutils [2.4.1,2.4.2)`)
  so FML refuses to load after either addon updates; remove this jar and re-check for an
  upstream fix before updating.
