#!/bin/sh

set -eu

# load: helper
if ! . "$HOME/.bash.d/.bash.init"; then
  print_err "Load required settings failed."
  exit 1
fi

# bundle file path
bundle_file="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/manifests/Nodefile"

# opening
echo
print_header "Init: nodejs configuration"

# required: mise
chk mise

print_info "Updating npm"

# run: update
if ! mise exec -- npm update --global 1>/dev/null; then
  print_warn "npm update failed."
fi

# check: Nodefile exists
if [ ! -f "$bundle_file" ]; then
  print_err "'$bundle_file' does not exists."
  exit 1
fi

print_info "Installing modules based on $(color green)$bundle_file$(color reset)"

# install: based on Nodefile
while IFS= read -r line; do
  case "$line" in
  '' | \#*)
    # skip blank lines and '#' comments
    continue
    ;;
  *)
    print_info "-> $line"
    if ! mise exec -- npm install --global "$line" 1>/dev/null; then
      print_err "$line install failed."
      exit 1
    fi
    ;;
  esac
done <"$bundle_file"

print_info "Cleaning npm"

if ! (mise exec -- npm cache clean --force >/dev/null 2>&1 && mise exec -- npm cache verify 1>/dev/null); then
  print_warn "npm cleanup failed."
fi

rm -rf "$HOME/.npm"

# closing
print_success "nodejs configuration finished"
echo
