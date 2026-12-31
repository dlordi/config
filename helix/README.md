# helix

- [keymap](https://docs.helix-editor.com/keymap.html)

- create a symlink for the configuration directory

  - on Windows, the configuration directory is `%APPDATA%\helix`

    ```bat
    mklink /D "%APPDATA%\helix" "%PATH_TO_THIS_REPO%\helix"
    ```

  - on Linux/MacOS, the configuration directory is `$HOME/.config/helix`
    ```sh
    mkdir -p "$HOME/.config/helix"
    ln -s "$PATH_TO_THIS_REPO/helix" "$HOME/.config/helix"
    ```

### add python support

- requirements
  - `nodejs` (via `npm`)
  - `python`!!

```bat
npm install --location=global pyright
:: py -m pip install -U ruff-lsp
```
