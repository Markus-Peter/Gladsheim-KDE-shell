# Gladsheim KDE shell

The KDE-specific part of Gladsheim's look: panel layouts, switches and the
theme command. The colours themselves come from the
[themes](https://github.com/Markus-Peter/themes) repo. The Gladsheim image
installs a pinned commit of this repo.

## Commands

| Command | What |
|---|---|
| `gladsheim-theme list` | all themes: Gladsheim (blue, default), Ember, Moss, Glacier, Blood Moon, Copper, Aurora – dark + light |
| `gladsheim-theme set <theme> [dark\|light]` | applies it to Plasma, KDE/Qt apps, GTK apps (Nautilus …), Flatpaks, Konsole |
| `gladsheim-layout top` | top bar (launcher, workspaces, clock, tray) + floating dock – default |
| `gladsheim-layout bottom` | classic KDE panel at the bottom |
| `gladsheim-buttons right\|left` | window buttons right (Windows) or left (Mac) |

At the first Plasma login each user gets the default theme, the `top` layout
and 4 workspaces (`gladsheim-first-look`, once; log in
`~/.local/state/gladsheim/first-look.log`).

## Layout

| Path | Installed to |
|---|---|
| `bin/` | `/usr/bin` |
| `libexec/` | `/usr/libexec` |
| `share/layouts/*.js` | `/usr/share/gladsheim/layouts` (Plasma desktop scripts) |
| `share/autostart/` | `/etc/xdg/autostart` |

`./install.sh <root>` installs everything. The themes are expected in
`/usr/share/gladsheim/themes` (the themes repo's `dist/`).

## Planned

Panel widgets (caffeine, reminder, theme picker – a pop-out panel towards the
middle of the screen), a switch in the panel for layout and buttons, rounded
window corners, Gladsheim icons.
