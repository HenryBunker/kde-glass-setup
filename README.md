# Frosted glass for KDE Plasma (CachyOS)

My setup for an Apple-style frosted glass look on Plasma 6 (Wayland), built on
[kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass) and the
[Glass](https://github.com/4v3ngR/Glass) app style, with the [Klassy](https://github.com/paulmcauley/klassy) window decoration (normal buttons, see-through titlebar).

## Why it breaks after updates
Both are compiled plugins built against the exact KWin and Qt on the system.
When CachyOS updates `kwin` or `qt6-base`, they stop loading until rebuilt.

## Use
```bash
bash setup.sh       # once: builds everything, installs the auto-rebuild hook,
                    # Konsole profile, terminal tiling and the look. Then log out/in.
```
After that, a pacman hook (`hooks/`) rebuilds the effect, Glass style and Klassy
automatically whenever kwin, kdecoration, qt6-base, qt6-declarative or
frameworkintegration update (log: `/var/log/glass-rebuild.log`). Log out and back in after such an update.

- `rebuild.sh`: pull the latest upstream code and rebuild by hand
- `apply-look.sh`: re-apply my look after tweaking its numbers (settings survive updates)
- `polonium-terminals.sh`: terminal-only tiling (Polonium is a script, never needs rebuilding)
- `konsole/`: navy Konsole colour scheme + profile
- `firefox/userChrome.css`: frosted Firefox toolbar
To build my own modified copies instead of upstream, set
`EFFECT_REPO=` / `THEME_REPO=` to my forks, or edit in `~/src` and run
`./rebuild.sh --no-pull`.

## Fine-tuning by hand
- Effect: System Settings → Window Management → Desktop Effects → Glass ⚙
- Window style: Colors & Themes → Application Style → Glass ⚙ (menu / toolbar / tab opacity)
- Decoration: Colors & Themes → Window Decorations → Klassy ⚙ (titlebar opacity, button icons/shape; buttons stay on the right)
- Konsole: Settings → Edit Current Profile → Appearance → Background transparency
- Plasma: theme Maia Transparent; the effect blurs the panel and popups

## After a system update, quick check
```bash
grep -E 'upgraded (kwin|qt6-base) ' /var/log/pacman.log | tail -3
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded glass
```
If the update is newer than your last rebuild, or the check prints `false`, run `./rebuild.sh`.
