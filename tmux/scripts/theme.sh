#!/usr/bin/env bash
if defaults read -g AppleInterfaceStyle &>/dev/null; then
  echo "frappe"
else
  echo "latte"
fi
