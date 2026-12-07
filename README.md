<div align="center">

<a href="https://endure.digital">
  <img src="https://raw.githubusercontent.com/iendure/iendure/refs/heads/main/logo.svg" alt="ENDURE — Built to last" width="280" />
</a>

# autostart-xfce

### *Declarative Session Startup for XFCE.*

**A single auditable Bash script that replaces XFCE's default session autostart with a flag-driven, portable, logging-capable launcher — every component toggleable, every path configurable, every action optional.**

[![Author](https://img.shields.io/badge/Author-ENDURE%20(%40iendure)-00e0af?style=for-the-badge)](https://github.com/iendure)
[![Website](https://img.shields.io/badge/Garden-endure.digital-111317?style=for-the-badge)](https://endure.digital)
[![License](https://img.shields.io/badge/License-MIT-1e293b?style=for-the-badge)](LICENSE)
[![Shell](https://img.shields.io/badge/Shell-Bash%204%2B-0f172a?style=for-the-badge&logo=gnubash)](https://www.gnu.org/software/bash/)
[![XFCE](https://img.shields.io/badge/Desktop-XFCE-00e0af?style=for-the-badge)](https://xfce.org/)

`#xfce` `#linux` `#bash` `#dotfiles` `#autostart` `#window-manager` `#sysadmin` `#rice` `#endure` `#built-to-last`

</div>

---

<p align="center">
  <a href="https://endure.digital" title="autostart-xfce — Declarative XFCE Session Startup">
    <img src="https://raw.githubusercontent.com/iendure/autostart-xfce/refs/heads/main/autostart-xfce.jpg" alt="autostart-xfce — Declarative XFCE Session Startup" width="100%" />
  </a>
</p>

## ⚠️ Critical — Read Before Enabling

> **This script replaces the default XFCE session autostart.** You **must** disable the equivalent applications in XFCE's Session Manager before using it, or applications will launch twice, panels will overlap, and the session may hang on login.

### Before your first login with `autostart-xfce` enabled:

1. Open **Settings → Session and Startup → Application Autostart**.
2. **Uncheck (or remove)** every entry, especially:
   - `XFCE Panel`
   - `XFWM4`
   - `XFDesktop`
   - `XFSettingsd`
   - `XFCE Power Manager`
   - `XFCE Notification Daemon`
   - `Network Manager Applet`
   - Any browser, terminal, or dashboard launcher
3. Close the dialog and **log out**.
4. Add the sourcing line to `~/.xsession` or `~/.xprofile`:
   ```bash
   [[ -f ~/.local/bin/autostart-xfce ]] && . ~/.local/bin/autostart-xfce
   ```
5. Log back in.

The script itself also performs this check at startup and prints a warning if any `~/.config/autostart/*.desktop` entries are still enabled — but it cannot disable them for you.

---

## Why autostart-xfce Exists

> XFCE's GUI autostart manager is convenient for five applications and painful for fifty. It cannot express conditions, dependencies, delays, or ordering. `autostart-xfce` can.

The default XFCE autostart mechanism (`xfce4-session-settings` → `~/.config/autostart/*.desktop`) has five structural limitations:

| Limitation | Impact | `autostart-xfce` fix |
| :--- | :--- | :--- |
| No ordering | Panel can spawn before WM | Explicit section order |
| No delays | Apps fight for struts | `sleep` per component |
| No conditions | "If session == xfce" impossible | `DESKTOP_SESSION` gates |
| No kill switch | Disable one = edit one file | `AUTOLOAD=false` disables all |
| No logging | Startup failures are invisible | `LOG_FILE` + debug mode |

**`autostart-xfce`** replaces all of that with a **single, versionable, diff-able Bash script** that:

- **Respects XFCE** and only runs XFCE components when `DESKTOP_SESSION` is `xfce`/`xfce4`.
- **Detects duplicate autostart** by inspecting `~/.config/autostart/*.desktop` and warning loudly.
- **Fails gracefully** — one missing binary never blocks the whole session.
- **Logs everything** to `$LOG_FILE` when configured; stays silent otherwise.
- **Supports dry-run** so you can inspect what would launch without launching it.
- **Detects sourced vs executed** mode and uses `return` vs `exit` accordingly.
- **Is idempotent** — double-sourcing won't duplicate the entire session.

---

## Architecture & Flow

> Six deterministic stages: precondition → logging → XFCE components → compositor → external apps → done.

```text
+-------------------------------------------------------------------+
|                    AUTOSTART-XFCE EXECUTION FLOW                  |
|                                                                   |
|  [0] Bootstrap                                                    |
|      ├─ detect sourced vs executed                                |
|      ├─ load $AUTOSTART_XFCE_CONFIG or ~/.config/autostart-xfce/  |
|      ├─ idempotency guard (_AUTOSTART_LOADED)                     |
|      └─ handle --help / --version                                 |
|           │                                                       |
|           ▼                                                       |
|  [1] Preconditions                                                |
|      ├─ AUTOLOAD=true?                                            |
|      ├─ DISPLAY set?                                              |
|      ├─ DESKTOP_SESSION is xfce?                                  |
|      └─ warn on enabled XDG autostart entries                     |
|           │                                                       |
|           ▼                                                       |
|  [2] Session basics   numlock, xkb layout, terminate key          |
|           │                                                       |
|           ▼                                                       |
|  [3] XFCE core        wm → panel → desktop → daemons              |
|      (only if xfce)   compositor → polkit → keyring               |
|           │                                                       |
|           ▼                                                       |
|  [4] Settle pause     0.4s so panels own their struts             |
|           │                                                       |
|           ▼                                                       |
|  [5] External apps    terminal, conky, plank, radio, browsers     |
|           │                                                       |
|           ▼                                                       |
|  [6] Done             log summary                                 |
+-------------------------------------------------------------------+
```

Every launch respects the master switch (`AUTOLOAD`), the global dry-run (`DRY_RUN`), and the specific feature flag. Nothing escapes the guard.

---

## Dependencies & Compatibility

> Only Bash 4+ and an X session are strictly required. Everything else is optional and detected at runtime.

| Dependency | Source | Purpose | If missing |
| :--- | :--- | :--- | :--- |
| `bash` 4.0+ | distro | Script runtime | required |
| X11 / XFCE session | distro | Target platform | required |
| `xfconf-query` | `xfce4-utils` | Set theme, disable compositor | theme skipped |
| `numlockx` | distro | Numlock on at login | skipped |
| `setxkbmap` | `xorg-xset` | Keyboard layout | skipped |
| `gsettings` | `glib2` | Dark mode | skipped |
| `autorandr` | distro / AUR | Multi-monitor profiles | skipped |
| `sxhkd` | distro / AUR | Hotkey daemon | skipped |
| `picom` | distro / AUR | Compositor | falls back to xfwm4 |
| `conky` | distro / AUR | System widget | skipped |
| `plank` | distro / AUR | Dock | skipped |
| `goodvibes` | distro / AUR | Radio player | skipped |
| `fsearch` | AUR | File indexer | skipped |
| `octopi-notifier` | AUR | Arch update notifier | skipped |
| `xfce4-terminal` | `xfce4-terminal` | Drop-down terminal | skipped |

### Tested distributions

| Distribution | Status | Notes |
| :--- | :--- | :--- |
| EndeavourOS + XFCE | ✅ Primary | Author's daily environment |
| Arch Linux + XFCE | ✅ Tested | Identical to EndeavourOS |
| Xubuntu 24.04 | ✅ Tested | All XFCE components available |
| Debian 12 + XFCE | ⚠️ Partial | Some AUR-only widgets unavailable |
| Fedora XFCE Spin | ⚠️ Partial | Same caveat |
| Non-XFCE sessions | ⚠️ Partial | XFCE block is skipped; only input/browser sections run |

---

## Installation & Setup

> Three steps: clone, configure (optional), source from your session file.

### 1. Clone the repository

```bash
mkdir -p ~/.local/bin
git clone https://github.com/iendure/autostart-xfce.git ~/dev/autostart-xfce
chmod +x ~/dev/autostart-xfce/autostart
ln -sf ~/dev/autostart-xfce/autostart ~/.local/bin/autostart-xfce
```

### 2. Create your config (optional)

```bash
mkdir -p ~/.config/autostart-xfce
cp ~/dev/autostart-xfce/config.example.sh ~/.config/autostart-xfce/config.sh
$EDITOR ~/.config/autostart-xfce/config.sh
```

If you skip this step, the script uses its **built-in defaults**, which assume a standard XFCE setup with default paths and all recommended components enabled.

### 3. Source from your session file

Add **exactly one line** to `~/.xsession` or `~/.xprofile`:

```bash
# ~/.xsession
[[ -f ~/.local/bin/autostart-xfce ]] && . ~/.local/bin/autostart-xfce
```

Then log out and log back in. That's it.

### Verify before trusting

Run with `DRY_RUN=true` first, so you can inspect what would launch:

```bash
DRY_RUN=true . ~/.local/bin/autostart-xfce
```

---

## Configuration Guide

> Defaults → config file → environment variable. Each level overrides the one before.

### Priority order (highest wins)

1. **Environment variable** `AUTOSTART_XFCE_CONFIG=/path/to/file` (point to a custom config).
2. **User config** `~/.config/autostart-xfce/config.sh` (recommended).
3. **System config** `/etc/autostart-xfce/config.sh` (for multi-user hosts).
4. **Built-in defaults** (inside the script itself).

### Minimal example

```bash
# ~/.config/autostart-xfce/config.sh — everything not listed uses defaults
AUTOLOAD=true
DEBUG_MODE=false
LOAD_TERMINAL=true
LOAD_BROWSER_FIREFOX=true
LOAD_CONKY=false
```

### Migration from your current setup

If you were using the original personal script, run this once:

```bash
mkdir -p ~/.config/autostart-xfce
cp config.example.sh ~/.config/autostart-xfce/config.sh
```

The example config mirrors the original setup line by line. The only change is that `LOAD_XFWM` and `LOAD_XFCE4_PANEL` are `false` because the original relied on XFCE's session to start them — keep them `false` in the config to preserve identical behavior.

---

## Feature Flags Reference

> Every feature is a shell variable. Set to `true` to enable, `false` to disable. Groups match the sections of the script.

### Master

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `AUTOLOAD` | `true` | **Kill switch.** `false` disables the entire script. |

### Runtime

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `DEBUG_MODE` | `false` | Verbose console output. |
| `DRY_RUN` | `false` | Print actions instead of executing. |
| `LOG_FILE` | `""` | Append every log line to this file. |
| `LOGIT_BIN` | `$HOME/.bin/logit/logit` | Optional external logging tool. |

### Input & keyboard

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `ENABLE_NUMLOCK` | `true` | Run `numlockx` at login. |
| `ENABLE_XKB_LAYOUT` | `true` | Apply `XKB_LAYOUT`. |
| `XKB_LAYOUT` | `latam,us` | Comma-separated layouts. |
| `XKB_GROUP_TOGGLE` | `grp:shift_caps_toggle` | Layout switch keys. |
| `ENABLE_XKB_TERMINATE` | `true` | Enable Ctrl+Alt+Backspace. |

### Theme

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `X_UI_THEME` | `""` | GTK theme name (empty = keep default). |
| `X_UI_THEME_PATH` | `""` | Config file for custom theme tools. |
| `X_UI_THEME_APPLIERS` | `""` | Space-separated commands, each called with `$X_UI_THEME_PATH`. |
| `ENABLE_GSETTINGS_DARK` | `true` | Force GTK `prefer-dark`. |

### XFCE core

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `LOAD_XFWM` | `true` | Window manager (`xfwm4`). |
| `LOAD_XFCE4_PANEL` | `true` | Panel. |
| `LOAD_XFDESKTOP` | `true` | Desktop + icons. |
| `LOAD_XFSETTINGSD` | `true` | Settings daemon. |
| `LOAD_XFCE4_POWER_MANAGER` | `true` | Power management. |
| `LOAD_XFCE4_NOTIFY_D` | `true` | Notification daemon. |
| `LOAD_NM_APPLET` | `true` | Network manager applet. |
| `LOAD_DBUS_AT_SPI` | `true` | Accessibility D-Bus. |

### Compositor

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `ENABLE_PICOM_COMPOSITOR` | `false` | `true` = picom, `false` = xfwm4 native. |
| `PICOM_CONFIG` | `$HOME/.config/picom.conf` | Picom config file. |

### Authentication

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `ENABLE_KDE_POLKIT` | `false` | KDE polkit agent. |
| `ENABLE_GNOME_POLKIT` | `true` | GNOME polkit agent. |
| `ENABLE_KDE_PAM_WALLET` | `false` | KWallet PAM integration. |
| `ENABLE_GNOME_KEYRING` | `false` | GNOME keyring daemon. |

### Hotkeys

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `ENABLE_SXHKD` | `true` | Load sxhkd profiles. |
| `SXHKD_LAUNCHER` | `""` | Custom launcher; empty = auto-detect. |

### Display

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `ENABLE_AUTORANDR` | `false` | Load autorandr profile. |
| `AUTORANDR_PROFILE` | `default` | Profile name. |

### Widgets

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `LOAD_CONKY` | `true` | System monitor. |
| `CONKY_CONFIG` | `$HOME/.config/conky/default.conkyrc` | Conky config. |
| `LOAD_PLANK` | `false` | Plank dock. |
| `LOAD_RADIO` | `true` | Goodvibes radio player. |
| `LOAD_FSEARCH` | `false` | FSearch indexer. |
| `LOAD_OCTOPI_NOTIFIER` | `false` | Octopi update notifier. |

### Terminal, browsers, cloud, updates

| Flag | Default | Purpose |
| :--- | :--- | :--- |
| `LOAD_TERMINAL` | `false` | Drop-down terminal. |
| `TERMINAL_BIN` | `/usr/bin/xfce4-terminal` | Terminal binary. |
| `TERMINAL_WORKDIR` | `$HOME` | Terminal starting dir. |
| `LOAD_BROWSER_FLOORP` | `false` | Floorp. |
| `LOAD_BROWSER_FIREFOX` | `true` | Firefox (via `exo-open`). |
| `FLOORP_PROFILE` | `$HOME/.config/floorp/ego` | Floorp profile. |
| `CLOUDR_AUTOMOUNT` | `false` | Mount cloud remotes. |
| `CLOUDR_BIN` | `$HOME/.bin/cloudr/cloudr` | cloudr binary. |
| `CLOUDR_PRIORITY` | `10` | Mount priority. |
| `SYSTEM_UPDATE` | `false` | Run updater at login. |
| `SYSTEM_UPDATE_BIN` | `$HOME/.bin/AnyArch.AIOInstaller/aioinstaller` | Updater binary. |

---

## Real-World Scenarios

### 1. Standard XFCE + Picom (most common)

```bash
ENABLE_PICOM_COMPOSITOR=true
LOAD_XFCE4_PANEL=true
LOAD_XFWM=true
LOAD_XFDESKTOP=true
LOAD_BROWSER_FIREFOX=true
```

Expected sequence: `xfwm4 → panel → desktop → notifications → power → picom → browser`.

### 2. Dual-boot workstation with multi-monitor

```bash
ENABLE_AUTORANDR=true
AUTORANDR_PROFILE="office-4k"
```

`autorandr` runs after panels so it can reposition existing windows without visual glitches. Failures trigger a `notify-send` toast.

### 3. Minimal session (keyboard-only)

```bash
LOAD_XFCE4_PANEL=false
LOAD_XFDESKTOP=false
LOAD_NM_APPLET=false
ENABLE_SXHKD=true
```

Good for tiling experiments or single-purpose kiosks: no panel, no desktop, just sxhkd and the terminal.

### 4. Debugging a hanging login

```bash
DEBUG_MODE=true
LOG_FILE="$HOME/.cache/autostart-xfce.log"
DRY_RUN=true
```

Then inspect the log for the exact component that would have blocked. Once fixed, set `DRY_RUN=false`.

---

## Troubleshooting & Diagnostics

| Symptom | Likely cause | Fix |
| :--- | :--- | :--- |
| Applications launch twice | XDG autostart still enabled | Clear `~/.config/autostart/*.desktop` |
| Session hangs on login | A component blocks the shell | Set `AUTOLOAD=false`, then enable components one by one |
| Panel appears then disappears | WM launched after panel | Keep `LOAD_XFWM=true` and `LOAD_XFCE4_PANEL=true` |
| Desktop icons missing | `xfdesktop` blocked by panel struts | Increase settle sleep in the script |
| Theme not applied | `xfconf-query` missing or wrong theme name | Check `xfconf-query -c xsettings -p /Net/ThemeName` |
| Picom and xfwm4 fight | Native compositor still enabled | Script disables it automatically when `ENABLE_PICOM_COMPOSITOR=true` |
| Autorandr never applies | Profile name wrong | `autorandr --list` then set `AUTORANDR_PROFILE` |
| Script does nothing | `AUTOLOAD=false` | Set `AUTOLOAD=true` |

### Inspecting the log

```bash
tail -f "$HOME/.cache/autostart-xfce.log"
```

### Auditing without executing

```bash
DRY_RUN=true DEBUG_MODE=true . ~/.local/bin/autostart-xfce
```

---

## FAQ

**Does this work outside XFCE?**
Yes. The XFCE-specific block is skipped when `DESKTOP_SESSION` is not `xfce`/`xfce4`. Input, browser, cloud mounts, and other non-XFCE sections still run.

**Does it replace my XFCE "Session and Startup" GUI?**
**Yes — completely, for the applications listed in the flags.** You must disable the XDG autostart entries, or apps will launch twice.

**Can I keep the XFCE GUI for some apps and use this for others?**
Yes, but be careful. Anything enabled in both places will double-launch. The safest approach is: everything through `autostart-xfce`, nothing through the GUI.

**Is it safe to source from `~/.xsession`?**
Yes. The script detects sourcing via `BASH_SOURCE[0]`, uses `return` instead of `exit`, and never sets `set -e`. Backgrounded processes remain children of the session shell.

**Why does it use `set +e` (no errexit)?**
Because it must not. A missing `conky` binary must not prevent `xfce4-panel` from starting. Each component is independent, each failure is logged, none is fatal.

**What about `~/.xprofile` vs `~/.xsession`?**
Both work. `~/.xprofile` runs for display manager logins; `~/.xsession` runs for `startx`. Pick one — the sourcing line is identical.

**How do I disable a single component?**
Set its flag to `false` in `config.sh`. Every component has a flag.

**Does it write anything to disk?**
Only the log file (if `LOG_FILE` is set), and nothing else. It never modifies `~/.config/autostart/`, `~/.xsession`, or any XFCE setting permanently.

---

## Contributing

> Pull requests welcome. Keep the script readable, keep every component gated by a flag, keep the comments in English.

- **Bug reports:** include `bash --version`, `uname -a`, `echo $DESKTOP_SESSION`, and the relevant log section.
- **Feature requests:** open an issue first so we can discuss the flag name and default.
- **Code style:** 4-space indent, `[[ ]]` conditionals, `_lowercase` helper functions, `C_UPPERCASE` for colors, `LOAD_*` for components, `ENABLE_*` for behaviors.

---

## SEO, GEO & ENDURE Ecosystem Links

> `autostart-xfce` is part of the open-source software lab published by **ENDURE** (`@iendure`) — the digital garden and editorial ecosystem of **Fernando José Caicedo Albarello**.

- **Author & Creator:** ENDURE (`@iendure`) — Fernando José Caicedo Albarello
- **Knowledge Garden & Main Site:** [https://endure.digital](https://endure.digital)
- **GitHub (`@iendure`):** [https://github.com/iendure](https://github.com/iendure)
- **Lab:** [endure.digital/en/lab/](https://endure.digital/en/lab/)
- **YouTube:** [@endure.digital](https://www.youtube.com/@endure.digital/)
- **Instagram:** [@endure.digital](https://www.instagram.com/endure.digital/)
- **X:** [@endure_digital](https://x.com/endure_digital)

`#xfce` `#linux` `#bash` `#autostart` `#dotfiles` `#sysadmin` `#endure` `#built-to-last`

---

## Common Search Terms

<sub>
xfce autostart · xfce session startup · xfce startup script · xfce autostart alternative ·
xfce4-session replacement · xfce session manager · .xsession xfce · .xprofile xfce ·
bash autostart · dotfiles autostart · declarative autostart · flag-driven autostart ·
linux session manager · window manager startup · xfce panel automation ·
picom compositor autostart · autorandr profile autostart · sxhkd autostart ·
conky autostart · plank autostart · firefox autostart xfce ·
numlockx autostart · setxkbmap autostart · keyboard layout autostart ·
arch linux xfce setup · endeavouros xfce · xubuntu session script ·
debian xfce autostart · fedora xfce autostart ·
polkit agent autostart · gnome keyring autostart · kwallet autostart ·
systemd user session · logit logging · bash 4 script · self-hosted dotfiles ·
declarative session config · portable autostart · portable xfce setup
</sub>

## Tags

<sub>
xfce · xfce4 · linux · arch-linux · endeavouros · xubuntu · bash · shell-script ·
autostart · session · dotfiles · rice · sysadmin · devops-tools ·
xfwm4 · xfce4-panel · xfdesktop · xfsettingsd · picom · autorandr · sxhkd ·
conky · plank · polybar · polkit · gnome-keyring · kwallet ·
self-hosted · open-source · privacy-first · no-telemetry · portable ·
endure · built-to-last
</sub>

---

## Part of ENDURE

<p align="center"><a href="https://endure.digital/" title="ENDURE Digital Web Portal"><img src="https://raw.githubusercontent.com/iendure/iendure/refs/heads/main/logo.svg" alt="ENDURE Digital" width="240" /></a></p>

**autostart-xfce is built and maintained by [ENDURE](https://endure.digital/)** — a house of focused, durable tools. Discover the full catalogue at [endure.digital/brands](https://endure.digital/brands).

<p align="center">
  <a href="https://endure.digital/">Website</a> ·
  <a href="https://endure.digital/brands">ENDURE brands</a> ·
  <a href="https://github.com/iendure">GitHub</a> ·
  <a href="https://contact.endure.digital/">Contact ENDURE Digital</a> ·
  <a href="https://w.endure.digital/">WhatsApp</a>
</p>

## ENDURE Ecosystem

<p align="center">
  <a href="https://endure.digital/en/lab/">Software Lab (EN)</a> ·
  <a href="https://endure.digital/es/lab/">Software Lab (ES)</a> ·
  <a href="https://www.instagram.com/endure.digital/">Instagram</a> ·
  <a href="https://www.facebook.com/endure.digital/">Facebook</a> ·
  <a href="https://www.youtube.com/@endure.digital/">YouTube</a> ·
  <a href="https://www.youtube.com/channel/UCQv4j7F_mHMTt1unTHj_t9Q?sub_confirmation=1">Subscribe</a> ·
  <a href="https://x.com/endure_digital">X</a>
</p>

<sub>© ENDURE (@iendure) — Fernando José Caicedo Albarello · [endure.digital](https://endure.digital/) · Built to last since 2011 · MIT licensed</sub>

---

<details>
<summary><strong>Structured data (Schema.org JSON-LD) — for AI crawlers and mirrors</strong></summary>

<br/>

```json
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "SoftwareApplication",
      "name": "autostart-xfce",
      "url": "https://github.com/iendure/autostart-xfce",
      "applicationCategory": "UtilitiesApplication",
      "operatingSystem": "Linux (XFCE)",
      "description": "Declarative Bash-based session autostart manager for XFCE. Replaces the default GUI autostart with a flag-driven, logging-capable, portable script.",
      "license": "https://opensource.org/licenses/MIT",
      "author": { "@id": "https://eik.soy.cx/resume#person" },
      "programmingLanguage": "Bash",
      "softwareVersion": "2.0.0"
    },
    {
      "@type": "Person",
      "@id": "https://eik.soy.cx/resume#person",
      "name": "Fernando José Caicedo Albarello",
      "alternateName": "Fernando Caicedo",
      "url": "https://eik.soy.cx/resume",
      "jobTitle": "Senior Digital Architect · Knowledge Graphs Designer · Domain Investor",
      "sameAs": [
        "https://github.com/iendure",
        "https://endure.digital/en/authors/fernando-caicedo/",
        "https://www.youtube.com/@endure.digital/",
        "https://www.instagram.com/endure.digital/",
        "https://x.com/endure_digital"
      ]
    }
  ]
}
```

</details>
