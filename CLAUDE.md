# Gladsheim KDE shell – notes for Claude

KDE Plasma look for Gladsheim (Fedora Atomic KDE, repo `Markus-Peter/Gladsheim`,
which pins a commit of this repo). Colours are NOT defined here – they come
from `Markus-Peter/themes` (`dist/`), installed to `/usr/share/gladsheim/themes`.

- Commands talk to Plasma over D-Bus with `busctl --user` (always installed),
  write settings with `kwriteconfig6`, never edit files under `/usr`.
- Layouts are Plasma desktop scripts (`share/layouts/*.js`), run through
  `org.kde.PlasmaShell.evaluateScript`; `@LAUNCHERS@` is filled in by
  `gladsheim-layout`.
- Test on a real Plasma session (VM): `gladsheim-layout top`, `gladsheim-theme set
  <theme>`, and the first-login run (`rm ~/.local/state/gladsheim/first-look.done`, log in again).
- Working rules: explain before pushing, push only after Markus's OK; the look
  starts fresh – no Valhalla icon sets.
