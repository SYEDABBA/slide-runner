# Asset inventory

Everything below is generated in code or shipped as a project file in `godot/godot`. No paid or
downloaded third-party asset is in the build today.

## Maps (8)

| # | name | short | zone |
|---|---|---|---|
| 0 | Sakura Canal | Sakura | 0 |
| 1 | Golden Harvest | Harvest | 2 |
| 2 | Sunset Canyon | Canyon | 2 |
| 3 | Mystic Temple | Temple | 1 |
| 4 | Neon Cyber | Neon | 1 |
| 5 | Glacier & Lava | Glacier | 1 |
| 6 | Sky Temple | Sky | 1 |
| 7 | IMPOSSIBLE | Impossible | 1 |

Environment geometry (trees, lamps, buildings, bridges, arches, hills, water, sky) is built from
primitives and generated meshes in `main.gd`. There are no imported 3D models or textures in the
project beyond `icon.svg` and the generated audio.

## Modes (10)

Solo Run, Race (online), Knock-Out Arena, Meteor Survival, Coin & Combo Frenzy, Open World Social,
Rising Hazard, Relay Squad, Trick Combo, Canal & Farm Rush.

## Skins (16)

Classic Mole, Sunny Fox, Panda Pal, Berry Bunny, Galaxy Cat, Golden Legend, Neon Samurai, Phoenix,
Slide Legend, Diamond Dragon, Shadow Shinobi, Cyber Street Runner, Sun Surfer, Mystic Kitsune,
Royal Nomad, Robo-Scout.

## Audio

Music and SFX are generated at build time by `tools/` scripts into `woohoo.b64` and the generated
tracks; there is no licensed sample library. Per-map soundtracks are not implemented yet.

## Fonts / UI

No custom font file: the project uses Godot's default font with theme overrides in `main.gd`
(the "uk kit" helpers: `uk_card`, `uk_pill_style`, `uk_bar_bg`, `uk_bar_fill`).

## What is missing for the 30-day spec

- 4 new maps (Celestial Aqua, Jungle Tempest, Crystal Kingdom, Ocean Titan): no assets yet.
- 8 new premium skins: not started.
- Per-map music, water ambience, character reaction audio: not started.
- Imported high-quality environment assets: none. Anything added must be CC0/licensed and recorded
  here with its source URL before it goes into a build.
