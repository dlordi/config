# superfile

- create a symlink for the configuration directory
  - on Windows, the configuration file is `%LOCALAPPDATA%\superfile\config.toml`

    ```bat
    if not exist "%LOCALAPPDATA%\superfile" md "%LOCALAPPDATA%\superfile"
    if exist "%LOCALAPPDATA%\superfile\config.toml" del "%LOCALAPPDATA%\superfile\config.toml"
    mklink "%LOCALAPPDATA%\superfile\config.toml" "%PATH_TO_THIS_REPO%\superfile\config.toml"
    ```
