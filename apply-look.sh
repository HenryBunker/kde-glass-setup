#!/usr/bin/env bash
# Henry's frosted-glass look: ~70% grey frost, medium blur, light refraction,
# rounded corners, subtle edge highlight. Edit the numbers and re-run;
# changes apply live. Slider ranges are in the comments.
set -euo pipefail
w() { kwriteconfig6 --file kwinrc --group "$1" --key "$2" "$3"; }
E=Effect-blurplus

# Effects: Glass on, stock blur + Translucency off (Translucency weakens blur)
w Plugins glassEnabled true
w Plugins blurEnabled false
w Plugins translucencyEnabled false
w Plugins contrastEnabled false

# Frost (blur 1-15, noise 0-14)
w $E BlurStrength 8
w $E DecorationBlurStrength 8
w $E DockBlurStrength 8
w $E NoiseStrength 2
w $E BlurDecorations true
w $E BlurDocks true
w $E BlurMenus true

# Midnight-navy tint (matches the NYC night sky), #AARRGGBB. 80 = 50% opaque (B3 = 70%, 66 = 40%).
# Lower AA = more see-through. Neutral grey alternative: '#B31E2226'
w $E TintColor '#80121A2A'
# Panel + Plasma popups: skip the navy tint so Maia Transparent stays see-through
w $E ExcludeDocks true
w $E ExcludeWidgets true
w $E Saturation 1.2     # keeps city lights colourful through the frost
w $E Brightness 1.0
w $E Contrast 1.0

# Rounded corners (px)
w $E TopCornerRadius 12
w $E BottomCornerRadius 12
w $E MenuCornerRadius 8
w $E DockCornerRadius 12

# Refraction, kept light (strength 0-20, edge size 0-20 in 10px steps, fringing 0-20)
w $E RefractionStrength 5
w $E RefractionEdgeSize 1       # small, so text near window edges is not bent
w $E RefractionRGBFringing 0

# Edge highlight, subtle (0-20)
w $E RimSpecular true
w $E RimSpecularScale 4

# Video players stay solid: no force-blur on these window classes
w $E BlurNonMatching true
w $E BlurMatching false
w $E WindowClasses "$(printf 'mpv\nvlc\nharuna\ncelluloid\nsmplayer')"
kwriteconfig6 --file glassrc --group Style --key OpaqueApps 'mpv,vlc,haruna,celluloid,smplayer'

# Window decoration: Klassy (normal minimize/maximize/close icons, not Mac
# circles), buttons on the RIGHT, nothing on the left. Titlebar 70% opaque.
w org.kde.kdecoration2 library org.kde.klassy
w org.kde.kdecoration2 theme Klassy
w org.kde.kdecoration2 ButtonsOnLeft ''
w org.kde.kdecoration2 ButtonsOnRight 'IAX'
k() { kwriteconfig6 --file klassy/klassyrc --group "$1" --key "$2" "$3"; }
k TitleBarOpacity TitleBarOpacityActive 70
k TitleBarOpacity TitleBarOpacityInactive 60
# App style stays Glass (transparent window backgrounds)
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Glass
# Glass colour scheme: transparent window backgrounds so the frost shows through
plasma-apply-colorscheme GlassDark

qdbus6 org.kde.KWin /KWin reconfigure
echo "Applied. Restart open apps to pick up the Glass style."
