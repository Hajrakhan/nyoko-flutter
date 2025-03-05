#!/bin/sh

# Fail this script if any subcommand fails.
set -e

# Enable debug mode if CI_DEBUG is set
if [ "$CI_DEBUG" = "true" ]; then
    set -x
fi

# Function to log messages
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1"
}

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# The default execution directory of this script is the ci_scripts directory.
if [ ! -d "$CI_PRIMARY_REPOSITORY_PATH" ]; then
    log "Error: CI_PRIMARY_REPOSITORY_PATH is not set or directory does not exist"
    exit 1
fi

cd "$CI_PRIMARY_REPOSITORY_PATH" || exit 1
log "Changed working directory to: $CI_PRIMARY_REPOSITORY_PATH"

# Install Flutter using git
log "Installing Flutter..."
git clone https://github.com/flutter/flutter.git "$HOME/flutter"
cd "$HOME/flutter" || exit 1
git checkout stable
cd "$CI_PRIMARY_REPOSITORY_PATH" || exit 1

# Add Flutter to PATH
export PATH="$PATH:$HOME/flutter/bin"
log "Added Flutter to PATH"

# Verify Flutter installation
if ! command_exists flutter; then
    log "Error: Flutter installation failed"
    exit 1
fi

# Install Flutter artifacts for iOS
log "Installing Flutter artifacts for iOS..."
flutter precache --ios

# Install Flutter dependencies
log "Installing Flutter dependencies..."
flutter pub get

# Install CocoaPods using gem (Xcode Cloud has Ruby pre-installed)
log "Installing CocoaPods..."
sudo gem install cocoapods

# Verify CocoaPods installation
if ! command_exists pod; then
    log "Error: CocoaPods installation failed"
    exit 1
fi

# Install CocoaPods dependencies
log "Installing CocoaPods dependencies..."
cd ios || exit 1
pod install

log "CI setup completed successfully"
exit 0