#!/bin/bash

LOG="/tmp/monitor-setup.log"
STATE="$HOME/.cache/monitor-profile"
echo "--- $(date) ---" >>"$LOG"

WP1=~/media/wallpapers/light-arch-linux.png
WP2=~/media/wallpapers/birds.png

profile="$1"

if [ -z "$profile" ]; then
    sleep 1

    if xrandr --query | grep -q "^HDMI-1 connected"; then
        profile="$(cat "$STATE" 2>/dev/null)"
        case "$profile" in
            notebook-esquerda | externo-only | externo) ;;
            *) profile="notebook-esquerda" ;;
        esac
    else
        profile="notebook"
    fi
fi

echo "Loading profile: $profile" >>"$LOG"
autorandr --load "$profile" >>"$LOG" 2>&1

case "$profile" in
    notebook-esquerda | externo-only | externo)
        mkdir -p "$(dirname "$STATE")"
        echo "$profile" >"$STATE"
        ;;
esac

# Wallpapers
case "$profile" in
    notebook-esquerda)
        feh --bg-scale "$WP2" "$WP1"
        ;;
    externo)
        feh --bg-scale "$WP1" "$WP2"
        ;;
    *)
        feh --bg-scale "$WP1"
        ;;
esac

case "$profile" in
    notebook)
        setxkbmap -layout br -variant abnt2 -option '' \
            -option terminate:ctrl_alt_bksp -option ctrl:swapcaps
        ;;
    *)
        setxkbmap -layout us -variant altgr-intl -option '' \
            -option terminate:ctrl_alt_bksp
        ;;
esac

echo "Current state: $(autorandr --current)" >>"$LOG"
