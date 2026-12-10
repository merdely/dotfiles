#!/usr/bin/env bash

SIZE=$(umbriel outputs -j | jq -r '.[] | select(.focused == true).usable_area | "\(.width)x\(.height)"')
if [[ ! "$SIZE" =~ ^[0-9]+x[0-9]+$ ]]; then
  echo "Error: Could not get screen size ($SIZE)" >&2
  exit 1
fi

WIDTH=$(( ${SIZE%x*} * 90 / 100 ))
HEIGHT=$(( ${SIZE#*x} * 90 / 100 ))

imv -W "$WIDTH" -H "$HEIGHT" "$@"
