# ~/.config/autostart-xfce/config.sh
#
# Copy this file and adjust as needed:
#   mkdir -p ~/.config/autostart-xfce
#   cp config.example.sh ~/.config/autostart-xfce/config.sh
#
# Only uncomment what you want to override. Defaults live in the script.
#
# This example mirrors the original personal setup of @iendure
# (EndeavourOS + XFCE + Picom-disabled + Alpher theme + SXHKD profiles).

# ── Master switch ──
AUTOLOAD=true
DEBUG_MODE=false
DRY_RUN=false

# ── Logging ──
LOG_FILE="$HOME/.cache/autostart-xfce.log"
LOGIT_BIN="$HOME/.bin/logit/logit"

# ── Input & keyboard ──
ENABLE_NUMLOCK=true
ENABLE_XKB_LAYOUT=true
XKB_LAYOUT="latam,us"
XKB_GROUP_TOGGLE="grp:shift_caps_toggle"
ENABLE_XKB_TERMINATE=true

# ── Theme ──
X_UI_THEME="Alpher-Cobalt"
X_UI_THEME_PATH="$HOME/.config/alpher-themes/cobalt.conf"
ENABLE_GSETTINGS_DARK=true

# ── Alpher theme integration (custom toolchain) ──
ENABLE_ALPHER_THEME=true
ALPHER_THEME_CONFIG="$HOME/.config/alpher-themes/cobalt.conf"
ALPHER_FIREFOX_PROFILES="$HOME/.config/floorp/ego \
                        $HOME/.config/mozilla/firefox/profile-ego \
                        $HOME/.config/mozilla/firefox/profile-domaining"

# ── XFCE core ──
LOAD_XFWM=false                # xfwm4 is started by XFCE session if enabled
LOAD_XFCE4_PANEL=false         # panel was started by session in original setup
LOAD_XFDESKTOP=true
LOAD_XFSETTINGSD=true
LOAD_XFCE4_POWER_MANAGER=true
LOAD_XFCE4_NOTIFY_D=true
LOAD_NM_APPLET=true
LOAD_DBUS_AT_SPI=true

# ── Compositor ──
ENABLE_PICOM_COMPOSITOR=false
PICOM_CONFIG="$HOME/.config/picom.conf"

# ── Authentication ──
ENABLE_KDE_POLKIT=false
ENABLE_GNOME_POLKIT=true
ENABLE_KDE_PAM_WALLET=false
ENABLE_GNOME_KEYRING=false

# ── Hotkeys ──
ENABLE_SXHKD=true
SXHKD_LAUNCHER="$HOME/.bin/sx/sx.start"

# ── Display ──
ENABLE_AUTORANDR=false
AUTORANDR_PROFILE=default

# ── Widgets ──
LOAD_CONKY=true
CONKY_CONFIG="$HOME/.config/conky/Alpher/default.conkyrc"
LOAD_PLANK=false
LOAD_RADIO=true
LOAD_FSEARCH=false
LOAD_OCTOPI_NOTIFIER=false

# ── Terminal ──
LOAD_TERMINAL=false
TERMINAL_BIN="/usr/bin/xfce4-terminal"
TERMINAL_WORKDIR="$HOME"

# ── Browsers ──
LOAD_BROWSER_FLOORP=false
LOAD_BROWSER_FIREFOX=true
FLOORP_PROFILE="$HOME/.config/floorp/ego"

# ── Cloud mounts ──
CLOUDR_AUTOMOUNT=true
CLOUDR_BIN="$HOME/.bin/cloudr/cloudr"
CLOUDR_PRIORITY=10

# ── Updates ──
SYSTEM_UPDATE=false
SYSTEM_UPDATE_BIN="$HOME/.bin/AnyArch.AIOInstaller/aioinstaller"