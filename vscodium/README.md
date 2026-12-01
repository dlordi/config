# vscodium

- create a symlink for the configuration files and directories
  - on Windows, the main configuration directory is `%APPDATA%\VSCodium\User`

    ```bat
    mklink "%APPDATA%\VSCodium\User\settings.json" "%PATH_TO_THIS_REPO%\vscodium\settings.json"
    mklink "%APPDATA%\VSCodium\User\keybindings.json" "%PATH_TO_THIS_REPO%\vscodium\keybindings.json"
    mklink /D "%APPDATA%\VSCodium\User\snippets" "%PATH_TO_THIS_REPO%\vscodium\snippets"
    ```

- install extensions listed in [`extensions.txt`](extensions.txt) using the following command

  ```bat
  for /f %i in (%PATH_TO_THIS_REPO%\vscodium\extensions.txt) do "%LOCALAPPDATA%\Programs\VSCodium\bin\codium.cmd" --install-extension %i
  ```
