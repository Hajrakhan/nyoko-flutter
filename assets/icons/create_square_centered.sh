#!/bin/bash
# Create square logo with centered original (no stretching)

WIDTH=1700
HEIGHT=741
SIZE=1700

# Calculate padding
PAD_TOP=$(( (SIZE - HEIGHT) / 2 ))
PAD_BOTTOM=$(( SIZE - HEIGHT - PAD_TOP ))

echo "Creating 1700x1700 square with logo centered"
echo "Padding: ${PAD_TOP}px top, ${PAD_BOTTOM}px bottom"

# Use sips to create black square and composite
# First create a black square
sips -c $SIZE $SIZE --setProperty format png --padColor 000000 qap_logo.png --out /tmp/black_square.png 2>/dev/null

# Then composite the logo in the center
# Note: sips doesn't have great compositing, so we'll use a workaround
# Create the square with padding using sips extend
sips --padToHeightWidth $SIZE $SIZE --padColor 000000 qap_logo.png --out qap_logo_square.png 2>&1

echo "Square logo created"
