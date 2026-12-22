#!/bin/sh
# Import, then run every test. Stops at the first failure.
# Set GODOT if the program isn't called "godot" on your computer.
set -e
cd "$(dirname "$0")"
GODOT="${GODOT:-godot}"
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . res://tests/tests.tscn
"$GODOT" --headless --fixed-fps 60 --path . res://tests/flow.tscn
"$GODOT" --headless --fixed-fps 60 --path . res://tests/robot.tscn
echo "All tests passed."
