# sway

- create a symlink for the configuration directory

  - on Linux, the configuration directory is `$HOME/.config/sway`
    ```sh
    mkdir -p "$HOME/.config/sway"
    ln -s "$PATH_TO_THIS_REPO/sway/config" "$HOME/.config/sway/config"
    ```
