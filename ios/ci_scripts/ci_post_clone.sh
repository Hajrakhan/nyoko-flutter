#!/bin/sh

# Fail this script if any subcommand fails.
set -e

# The default execution directory of this script is the ci_scripts directory.
cd $CI_PRIMARY_REPOSITORY_PATH # change working directory to the root of your cloned repo.

# Install Flutter using git.
git clone https://github.com/flutter/flutter.git $HOME/flutter
cd $HOME/flutter
git checkout stable
cd $CI_PRIMARY_REPOSITORY_PATH
export PATH="$PATH:$HOME/flutter/bin"

# Install Flutter artifacts for iOS (--ios), or macOS (--macos) platforms.
flutter precache --ios

# Install Flutter dependencies.
flutter pub get

# Install CocoaPods using Homebrew.
HOMEBREW_NO_AUTO_UPDATE=1 # disable homebrew's automatic updates.
brew install cocoapods

# Install CocoaPods dependencies.
cd ios && pod install

# Create directory for result stream
mkdir -p /Volumes/workspace/tmp

# Archive the app for Xcode Cloud
xcodebuild archive \
  -workspace /Volumes/workspace/repository/ios/Runner.xcworkspace \
  -scheme Runner \
  -destination generic/platform=iOS \
  -archivePath /Volumes/workspace/build.xcarchive \
  -derivedDataPath /Volumes/workspace/DerivedData \
  -resultBundleVersion 3 \
  -resultBundlePath /Volumes/workspace/resultbundle.xcresult \
  -resultStreamPath /Volumes/workspace/tmp/resultBundleStreamf8dd0c9c-9522-41cd-8f4a-b4c64dbe718a.json \
  -IDEPostProgressNotifications=YES \
  CODE_SIGN_IDENTITY=- \
  AD_HOC_CODE_SIGNING_ALLOWED=YES \
  CODE_SIGN_STYLE=Automatic \
  DEVELOPMENT_TEAM=HQG59F95LJ \
  COMPILER_INDEX_STORE_ENABLE=NO \
  -hideShellScriptEnvironment

exit 0