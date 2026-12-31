# winc

- create a symlink to the configuration file

  - on Windows, the configuration file is `%APPDATA%\winc\config.json`

    ```bat
    mklink "%APPDATA%\winc\config.json" "%PATH_TO_THIS_REPO%\winc\config.json"
    ```

  - on Linux, the configuration file is `$HOME/.config/winc/config.json`

    ```sh
    mkdir -p "$HOME/.config/winc"
    ln -s "$PATH_TO_THIS_REPO/winc/config.json" "$HOME/.config/winc/config.json"
    ```
