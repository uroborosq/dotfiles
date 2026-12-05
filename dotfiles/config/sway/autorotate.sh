#!/bin/sh
# Автоповорот встроенного экрана по акселерометру (через iio-sensor-proxy).
# Sway сам этого не делает. Тачскрин и стилус привязаны к eDP-1
# через map_to_output (config.d/input), поэтому поворачиваются вместе с ним.

OUTPUT=eDP-1

rotate() {
    case "$1" in
        normal)    t=normal ;;
        bottom-up) t=180 ;;
        left-up)   t=270 ;;
        right-up)  t=90 ;;
        *)         return ;;
    esac
    swaymsg output "$OUTPUT" transform "$t" >/dev/null
}

monitor-sensor --accel | while IFS= read -r line; do
    case "$line" in
        *"Accelerometer orientation changed: "*)
            rotate "${line##*changed: }" ;;
        *"Has accelerometer (orientation: "*)
            o="${line##*orientation: }"
            rotate "${o%%,*}" ;;
    esac
done
