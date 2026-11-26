# dotfiles

dotfiles managed by chezmoi

## Installation

### macOS

```sh
xcode-select --install
```

Wait for Command Line Tools installation to finish, then run:

```sh
cd "$HOME" && sh -c "$(curl -fsLS get.chezmoi.io/lb)" -- init --apply nekrassov01
```

Setup continues after failed steps and prints a final summary. If any step fails,
`chezmoi apply` returns an error; fix the cause and rerun it.

## Features

Set up the following in one shot:

- Home directory settings
- Bash setup
- Git setup, including config-based pre-commit hooks
- Homebrew package management
- mise runtime and task management
- Zed settings and keymap management
- PowerShell setup and configuration
- macOS preferences
- Pluggable task management via mise
- Claude Code configuration
- Custom test templates for gotests

## Gotests

The custom test template omits per-case `before` and `after` hooks by default.
Enable them when needed:

```sh
gotests -template_params '{"hooks":true}' [options] PATH ...
```

## Todo

- [ ] Add Windows setup
- [ ] Add Linux setup
- [ ] GitHub Actions

## Author

[nekrassov01](https://github.com/nekrassov01)

## License

[MIT](https://github.com/nekrassov01/dotfiles/blob/main/LICENSE)
