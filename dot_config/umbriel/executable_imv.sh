#!/usr/bin/env bash

usage() {
  echo "usage: ${0##*/}"
  echo
  echo "Options:"
  echo "  --help         : this help text"
  echo "  --man          : show imv(1) manual page"
  echo "  --width PERC % : no argument"
  echo "  -height PERC % : required argument"
  exit "${1:-0}"
}

WIDTH_PERC=90
HEIGHT_PERC=90
ARGS=()

while (( $# )); do
  case $1 in
    --help)     usage ;;
    --man)      man imv; exit 0 ;;
    --width)    WIDTH_PERC=${2:?--width needs a value}; shift 2 ;;
    --width=*)  WIDTH_PERC=${1#*=}; shift ;;
    --height)   HEIGHT_PERC=${2:?--height needs a value}; shift 2 ;;
    --height=*) HEIGHT_PERC=${1#*=}; shift ;;
    --)         shift; ARGS+=("$@"); break ;;
    *)          ARGS+=("$1"); shift ;;
  esac
done
set -- "${ARGS[@]}"

SIZE=$(umbriel outputs -j | jq -r '.[] | select(.focused == true).usable_area | "\(.width)x\(.height)"')
if [[ ! "$SIZE" =~ ^[0-9]+x[0-9]+$ ]]; then
  echo "Error: Could not get screen size ($SIZE)" >&2
  exit 1
fi

WIDTH=$(( ${SIZE%x*} * WIDTH_PERC / 100 ))
HEIGHT=$(( ${SIZE#*x} * HEIGHT_PERC / 100 ))

imv -W "$WIDTH" -H "$HEIGHT" "$@"
