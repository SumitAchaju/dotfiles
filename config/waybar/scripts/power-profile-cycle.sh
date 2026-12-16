#!/bin/sh
# Cycle power profile: performance -> balanced -> power-saver -> performance
case "$(powerprofilesctl get)" in
    performance) next=balanced ;;
    balanced) next=power-saver ;;
    *) next=performance ;;
esac
powerprofilesctl set "$next" && notify-send -a "Power" -t 2000 "Power profile" "$next"
