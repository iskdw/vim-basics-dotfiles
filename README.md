# vim-basics-dotfiles

Minimal Vim configuration with line numbers, four-space indentation, and a small linker that keeps existing dotfiles safe. The installer reads `config/vim-basics.yml`, creates Vim state directories, and links `.vimrc` into the home directory.

```sh
./install.sh --dry-run
```

Run `./tests/check.sh` after editing the configuration.
