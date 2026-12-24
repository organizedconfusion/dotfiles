# dotfiles

Configuration files. Use GNU stow to manage symlinks.

1. Clone into ~ (i.e. `~/dotfiles`). GNU stow uses the parent directory as the default target. If elsewhere, use `stow -t ~ <dirs>`
2. Run `stow <dirs>` where `<dirs>` is a list of the directories you want to create symlinks for. (e.g. `stow bash git nvim`)

If a directory structure changes, run `stow -R <dir>`.

## Templates

`templates/` is not a stow package. Copy files from it into a project (e.g. `cp templates/.clang-format <project>/`).

## Themes

`theme <name>` switches the colourscheme for nvim, bat, delta, kitty and Windows Terminal (run `theme` to list names). The kitty theme comes from `kitten themes`, so it needs a network connection the first time; gruvbox-material variants all map to the one kitty theme for their hardness and light/dark.

`windows-terminal/` is not a stow package: Windows Terminal doesn't follow WSL symlinks, so `wt-sync` (also run by `theme`) copies `settings.json` plus `schemes.json` to Windows. Edits made in the Windows Terminal UI are overwritten on the next sync.
