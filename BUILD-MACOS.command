#!/bin/bash
cd "$(dirname "$0")"
echo "== LiteSur builder for macOS =="
echo "This builds the ISO inside a Debian container. Nothing Linux gets installed as your OS."
echo
ENGINE=""
if command -v docker >/dev/null 2>&1; then ENGINE=docker;
elif command -v podman >/dev/null 2>&1; then ENGINE=podman; fi
if [ -z "$ENGINE" ]; then
  echo "Docker / Podman not found."
  echo "Two options:"
  echo "  1. Install Docker Desktop or Podman, open it once, double-click this file again."
  echo "  2. No-install route: upload this folder to a GitHub repo, go to Actions,"
  echo "     run 'Build LiteSur ISO', download the artifact when it finishes."
  echo
  read -p "Press Enter to close..."
  exit 1
fi
if ! $ENGINE info >/dev/null 2>&1; then
  echo "$ENGINE is installed but not running. Open it, wait until it is ready, try again."
  read -p "Press Enter to close..."
  exit 1
fi
echo "Building with $ENGINE... leave this window open."
$ENGINE run --rm --privileged -v "$PWD:/src" debian:trixie bash /src/build-inside.sh
if [ $? -ne 0 ]; then
  echo
  echo "BUILD FAILED. Send the last lines of build.log"
  read -p "Press Enter to close..."
  exit 1
fi
echo
echo "DONE. LiteSur-1.0-amd64.iso is in this folder."
ls -lh LiteSur-1.0-amd64.iso
open -R LiteSur-1.0-amd64.iso 2>/dev/null || true
read -p "Press Enter to close..."
