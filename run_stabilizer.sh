#!/bin/bash
# Enhanced Video Stabilizer Launcher

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Change to script directory
cd "$SCRIPT_DIR"

# Check if Python GUI exists
if [ ! -f "stabilizer_gui.py" ]; then
    echo "Error: stabilizer_gui.py not found in $SCRIPT_DIR"
    exit 1
fi

# Launch the GUI
echo "Starting Enhanced Video Stabilizer..."
python3 stabilizer_gui.py

