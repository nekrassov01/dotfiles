#!/bin/sh

set -eu

# load: helper
if ! . "$HOME/.bash.d/.bash.init"; then
  print_err "Load required settings failed."
  exit 1
fi

# Run setup commands with a consistent error policy.
run_pwsh() {
  pwsh -Command "\$ErrorActionPreference = 'Stop'; $1"
}

# bundle file path
bundle_file="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/manifests/Pwshfile"

# opening
echo
print_header "Init: PowerShell configuration"

# required: pwsh
chk pwsh

print_info "Updating PowerShell"

# run: update
if ! brew upgrade powershell 1>/dev/null; then
  print_warn "PowerShell update failed."
fi

# check: module list exists
if [ ! -f "$bundle_file" ]; then
  print_err "'$bundle_file' does not exists."
  exit 1
fi

# check: trust psgallery if not trusted
print_info "Enable access to PSGallery"
run_pwsh 'Enable-PSGallery' 1>/dev/null

# install: pwsh user-selected modules
print_info "Installing pwsh modules based on $(color green)$bundle_file$(color reset)"
(MODULE_LIST="$bundle_file" run_pwsh "Install-UserModule -ModuleList \$env:MODULE_LIST" 1>/dev/null)

# update: pwsh user-selected modules
print_info "Updating and cleaning pwsh modules"
(MODULE_LIST="$bundle_file" run_pwsh "Optimize-UserModule -ModuleList \$env:MODULE_LIST" 1>/dev/null)

# closing
print_success "PowerShell configuration finished"
echo
