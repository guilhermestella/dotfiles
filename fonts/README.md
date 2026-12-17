# Fonts

This directory contains font files to be installed on Linux.

## Install fonts

Use `stow fonts` at root of `dotfiles`.

## Reload fonts

After installing new fonts, refresh the font cache so applications pick them up:

```sh
fc-cache -fv
```

- `-f` forces regeneration of the cache
- `-v` verbose output

You may need to restart applications (or log out and back in) for the new fonts to appear everywhere.

Verify the font is available:

```sh
fc-list | grep -i <font-name>
```

