#!/bin/sh

# reference: this based on
# https://github.com/kdeldycke/dotfiles/blob/main/macos-config.sh
# https://github.com/mathiasbynens/dotfiles/blob/main/.macos

set -u

# load: helper
if ! . "$HOME/.bash.d/.bash.init"; then
  print_err "Load required settings failed."
  exit 1
fi

# Preferences are best-effort; report failures and continue with other settings.
run_setting() {
  if "$@"; then
    return 0
  fi
  print_warn "Could not apply: $*"
  return 1
}

# Ask once; privileged settings must not prompt again after authentication fails.
sudo_keepalive_pid=''
if run_setting sudo -v; then
  while sudo -n true; do
    sleep 60
    kill -0 "$$" || exit
  done 2>/dev/null &
  sudo_keepalive_pid=$!
fi
finder_plist=''
cleanup() {
  if [ -n "$sudo_keepalive_pid" ]; then
    kill "$sudo_keepalive_pid" 2>/dev/null || true
  fi
  if [ -n "$finder_plist" ]; then
    rm -f "$finder_plist"
  fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# opening
echo
print_header "macOS: default configuration"

# Close system settings before process
run_setting osascript -e 'tell application "System Settings" to quit'

# ----------------------------------------------------------
print_info "Setting up General UI/UX"
# ----------------------------------------------------------

# Disable the startup chime when supported.
run_setting sudo -n /usr/sbin/nvram StartupMute=%01

run_setting defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 1
run_setting defaults write NSGlobalDomain AppleReduceDesktopTinting -bool true
run_setting defaults write NSGlobalDomain AppleShowScrollBars -string "Always"
run_setting defaults write NSGlobalDomain AppleScrollerPagingBehavior -bool true
run_setting defaults write NSGlobalDomain AppleWindowTabbingMode -string "Always"
run_setting defaults write NSGlobalDomain AppleFontSmoothing -int 1
run_setting defaults write NSGlobalDomain NSCloseAlwaysConfirmsChanges -bool true
run_setting defaults write NSGlobalDomain NSQuitAlwaysKeepsWindows -bool false
run_setting defaults write NSGlobalDomain NSUseAnimatedFocusRing -bool false
run_setting defaults write NSGlobalDomain NSToolbarTitleViewRolloverDelay -float 0
run_setting defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
run_setting defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
run_setting defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
run_setting defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true
run_setting defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false
run_setting defaults write NSGlobalDomain NSTextShowsControlCharacters -bool true
run_setting defaults write NSGlobalDomain NSDisableAutomaticTermination -bool true
run_setting defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
run_setting defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
run_setting defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
run_setting defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
run_setting defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

run_setting defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true
run_setting defaults write com.apple.LaunchServices LSQuarantine -bool false
run_setting defaults write com.apple.systempreferences NSQuitAlwaysKeepsWindows -bool false
run_setting defaults write com.apple.CrashReporter UseUNC 0
run_setting defaults write com.apple.CrashReporter DialogType basic
run_setting defaults write com.apple.helpviewer DevMode -bool true
run_setting defaults write com.apple.NetworkBrowser BrowseAllInterfaces -bool true
run_setting defaults write com.apple.TextEdit RichText -int 0
run_setting defaults write com.apple.terminal StringEncodings -array 4

#/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -kill -r -domain local -domain system -domain user

run_setting sudo -n defaults write /Library/Preferences/com.apple.loginwindow AdminHostInfo HostName
run_setting sudo -n defaults write /Library/Preferences/com.apple.loginwindow showInputMenu -bool true
run_setting sudo -n defaults write /Library/Preferences/com.apple.windowserver DisplayResolutionEnabled -bool true
run_setting sudo -n systemsetup -settimezone "Asia/Tokyo"

# ----------------------------------------------------------
print_info "Setting up Menu Bar"
# ----------------------------------------------------------

run_setting defaults write NSGlobalDomain AppleEnableMenuBarTransparency -bool false
run_setting defaults write NSGlobalDomain userMenuExtraStyle -int 2
run_setting defaults write com.apple.menuextra.battery ShowPercent -string "YES"
run_setting defaults write com.apple.menuextra.battery ShowTime -string "NO"

# ----------------------------------------------------------
print_info "Setting up Device Utilities"
# ----------------------------------------------------------

run_setting defaults write NSGlobalDomain com.apple.trackpad.scaling -float 3
run_setting defaults write NSGlobalDomain com.apple.mouse.scaling -float 1.5
run_setting defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
run_setting defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false
run_setting defaults write NSGlobalDomain KeyRepeat -int 1
run_setting defaults write NSGlobalDomain InitialKeyRepeat -int 12
run_setting defaults write NSGlobalDomain AppleKeyboardUIMode -int 3
run_setting defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

run_setting defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
run_setting defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 2
run_setting defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool true
run_setting defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerDrag -bool true
run_setting defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool true

run_setting defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
run_setting defaults -currentHost write NSGlobalDomain com.apple.trackpad.trackpadCornerClickBehavior -int 1
run_setting defaults -currentHost write NSGlobalDomain com.apple.trackpad.enableSecondaryClick -bool true

#defaults write com.apple.universalaccess closeViewScrollWheelToggle -bool true
#defaults write com.apple.universalaccess closeViewZoomFollowsFocus -bool true
#defaults write com.apple.universalaccess HIDScrollZoomModifierMask -int 262144

# ----------------------------------------------------------
print_info "Setting up Screen"
# ----------------------------------------------------------

run_setting defaults write com.apple.screensaver askForPassword -int 1
run_setting defaults write com.apple.screensaver askForPasswordDelay -int 0
run_setting defaults write com.apple.screencapture location -string "${HOME}/Desktop"
run_setting defaults write com.apple.screencapture type -string "png"
run_setting defaults write com.apple.screencapture disable-shadow -bool true

# ----------------------------------------------------------
print_info "Setting up Animation-off"
# ----------------------------------------------------------

run_setting defaults write com.apple.finder AnimateWindowZoom -bool false
run_setting defaults write NSGlobalDomain NSInitialToolTipDelay -integer 0
run_setting defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
run_setting defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
run_setting defaults write NSGlobalDomain QLPanelAnimationDuration -float 0

# ----------------------------------------------------------
print_info "Setting up Finder"
# ----------------------------------------------------------

run_setting defaults write com.apple.finder QuitMenuItem -bool true
run_setting defaults write com.apple.finder DisableAllAnimations -bool true
run_setting defaults write com.apple.finder NewWindowTarget -string "PfDe"
run_setting defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/"
run_setting defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false
run_setting defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
run_setting defaults write com.apple.finder ShowMountedServersOnDesktop -bool false
run_setting defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false
run_setting defaults write com.apple.finder AppleShowAllFiles -bool true
run_setting defaults write com.apple.finder ShowStatusBar -bool true
run_setting defaults write com.apple.finder ShowPathbar -bool true
run_setting defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
run_setting defaults write com.apple.finder _FXSortFoldersFirst -bool true
run_setting defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
run_setting defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
run_setting defaults write com.apple.finder OpenWindowForNewRemovableDisk -bool true
run_setting defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
run_setting defaults write com.apple.finder WarnOnEmptyTrash -bool false
run_setting defaults write com.apple.finder FXInfoPanesExpanded -dict General -bool true OpenWith -bool true Privileges -bool true
run_setting defaults write com.apple.finder QLEnableTextSelection -bool true
run_setting defaults write com.apple.finder CreateDesktop -bool false

run_setting defaults write NSGlobalDomain AppleShowAllExtensions -bool true
run_setting defaults write NSGlobalDomain com.apple.springing.enabled -bool true
run_setting defaults write NSGlobalDomain com.apple.springing.delay -float 0

run_setting defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
run_setting defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

run_setting defaults write com.apple.frameworks.diskimages skip-verify -bool true
run_setting defaults write com.apple.frameworks.diskimages skip-verify-locked -bool true
run_setting defaults write com.apple.frameworks.diskimages skip-verify-remote -bool true
run_setting defaults write com.apple.frameworks.diskimages auto-open-ro-root -bool true
run_setting defaults write com.apple.frameworks.diskimages auto-open-rw-root -bool true

# Edit an exported plist so missing keys can be added without replacing other preferences.
set_finder_preference() {
  if /usr/libexec/PlistBuddy -c "Print :$1" "$finder_plist" >/dev/null 2>&1; then
    run_setting /usr/libexec/PlistBuddy -c "Set :$1 $3" "$finder_plist"
  else
    run_setting /usr/libexec/PlistBuddy -c "Add :$1 $2 $3" "$finder_plist"
  fi
}

if finder_plist=$(mktemp "${TMPDIR:-/tmp}/dotfiles-finder.XXXXXX"); then
  if run_setting defaults export com.apple.finder "$finder_plist"; then
    for view in DesktopViewSettings FK_StandardViewSettings StandardViewSettings; do
      set_finder_preference "$view:IconViewSettings:showItemInfo" bool true
      set_finder_preference "$view:IconViewSettings:arrangeBy" string grid
      set_finder_preference "$view:IconViewSettings:gridSpacing" real 100
      set_finder_preference "$view:IconViewSettings:iconSize" real 80
    done
    set_finder_preference 'DesktopViewSettings:IconViewSettings:labelOnBottom' bool false
    if run_setting plutil -lint "$finder_plist"; then
      run_setting defaults import com.apple.finder "$finder_plist"
    fi
  fi
else
  print_warn "Could not create a temporary file for Finder preferences."
fi

run_setting chflags nohidden "$HOME/Library"
run_setting sudo -n chflags nohidden /Volumes

# ----------------------------------------------------------
print_info "Setting up Dock"
# ----------------------------------------------------------

run_setting defaults write com.apple.dock mouse-over-hilite-stack -bool true
run_setting defaults write com.apple.dock tilesize -int 54
run_setting defaults write com.apple.dock magnification -bool false
run_setting defaults write com.apple.dock mineffect -string "scale"
run_setting defaults write com.apple.dock minimize-to-application -bool true
run_setting defaults write com.apple.dock enable-spring-load-actions-on-all-items -bool true
run_setting defaults write com.apple.dock show-process-indicators -bool true
run_setting defaults write com.apple.dock launchanim -bool false
run_setting defaults write com.apple.dock expose-animation-duration -float 0.1
run_setting defaults write com.apple.dock mru-spaces -bool false
run_setting defaults write com.apple.dock autohide -bool false
#defaults write com.apple.dock autohide-delay -float 0
#defaults write com.apple.dock autohide-time-modifier -float 0
run_setting defaults write com.apple.dock showhidden -bool true
run_setting defaults write com.apple.dock show-recents -bool false

# Legacy Launchpad databases are not used by Spotlight's Apps view on macOS 26+.
if macos_version=$(sw_vers -productVersion); then
  macos_major=${macos_version%%.*}
  case "$macos_major" in
  '' | *[!0-9]*) print_warn "Could not determine macOS version; skipping legacy Dock cleanup." ;;
  *)
    if [ "$macos_major" -lt 26 ] && [ -d "$HOME/Library/Application Support/Dock" ]; then
      run_setting find "$HOME/Library/Application Support/Dock" -mindepth 1 -maxdepth 1 -type f -name '*-*.db' -delete
    fi
    ;;
  esac
else
  print_warn "Could not determine macOS version; skipping legacy Dock cleanup."
fi

# ----------------------------------------------------------
print_info "Setting up Google Chrome"
# ----------------------------------------------------------

run_setting defaults write com.google.Chrome AppleEnableSwipeNavigateWithScrolls -bool false
run_setting defaults write com.google.Chrome AppleEnableMouseSwipeNavigateWithScrolls -bool false
run_setting defaults write com.google.Chrome DisablePrintPreview -bool true
run_setting defaults write com.google.Chrome PMPrintingExpandedStateForPrint2 -bool true

# ----------------------------------------------------------
print_info "Killall processes"
# ----------------------------------------------------------

for app in "Dock" "Finder" "Google Chrome" "SystemUIServer"; do
  killall "$app" >/dev/null 2>&1 || true
done

print_success "macOS default configuration finished"
echo
