# Wallpapers

Rotated by i3 every 15 minutes (`feh --randomize`); `$mod+Shift+w` picks a new one.

| File | Subject | Source |
|---|---|---|
| `andromeda.jpg` | Andromeda Galaxy | |
| `roman-abell-3128.jpg` | Galaxy cluster Abell 3128 | Roman first images |
| `roman-carina-nebula.jpg` | Carina Nebula Complex | Roman first images |
| `roman-fornax-a.jpg` | Fornax A (NGC 1316) and NGC 1317 | Roman first images |
| `roman-large-magellanic-cloud.jpg` | Large Magellanic Cloud core | Roman first images |
| `roman-milky-way-core.jpg` | Milky Way core | Roman first images |
| `roman-orion-nebula.jpg` | Orion Nebula | Roman first images |

Roman images: NASA Nancy Grace Roman Space Telescope first images, released
2026-12-07. Credit: NASA, STScI. Source:
https://www.stsci.edu/roman/news-and-events/roman-first-images

The `roman-*` files are 3840x2160 crops of the deep-zoom releases
(`https://stsci-opo.org/STScI-<id>/manifest.dzi`), trimmed to avoid the
black mosaic edges, with a small subject label bottom-right.

## Rebuilding

`scripts/roman-wallpapers.py` holds the image IDs, crops and labels. The
toolchain (Python, Pillow, DejaVu Sans) is pinned by `flake.lock`:

    nix run .#roman-wallpapers                    # all, into wallpaper/
    nix run .#roman-wallpapers -- wallpaper orion-nebula   # one image

Output is byte-identical for the same `flake.lock` and source tiles.
