#!/bin/bash
# The engine tests that cover this port's changes. No game files needed; a window may flash up for a moment.
set -euo pipefail
cd "$(dirname "$0")/../nx18"; out=$(mktemp -d); trap 'rm -rf "$out"' EXIT; id=0100E66010ADE000
for t in test_patches test_game_profile test_docs test_split_cpck; do .venv/bin/python dm/tools/tests/$t.py; done
for t in t_net_local t_net_local_off t_net_eventfd t_server_environment t_symbols t_cheats; do make -s -C dm/host/tests GAME=$id B="$out" "$out/$t"; "$out/$t"; done
for t in t_fresh_buffer t_pcm_kernel t_stale_float; do make -s -C dm/gfx/tests GAME=$id check_$t; done
