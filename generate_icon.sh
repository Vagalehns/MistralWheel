#!/bin/bash
# This script helps generate the icon.png from icon.svg
# You can run this on your macOS machine

# Check if ImageMagick is installed
if command -v convert &> /dev/null; then
    echo "Generating icon.png from icon.svg using ImageMagick..."
    convert -background none -density 300 icons/icon.svg -define icon:auto-resize=16,32,64,128,256,512,1024 icons/icon.png
    echo "Icon generated!"
else
    echo "ImageMagick not found. Please install it first:"
    echo "  brew install imagemagick"
    echo "Or manually create a 1024x1024 PNG icon and save it as icons/icon.png"
fi
