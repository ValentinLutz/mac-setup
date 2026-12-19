# ssh

## GitHub Setup

1. **Create a GitHub SSH Key** (set a strong passphrase, it is stored in the macOS Keychain)
    ```shell
    ssh-keygen -t ed25519 -a 100 -C "vlutz" -f ~/.ssh/github.com
    ```

2. **Add the Public Key to GitHub**
   - Copy `~/.ssh/github.com.pub` and add it in [GitHub SSH Keys Settings](https://github.com/settings/keys)

3. **Run the Installation Script**
    ```shell
    make ssh
    ```

## Optional: Additional Servers or Git Hosts (for example GitLab)

Use a separate Ed25519 key per host or service instead of reusing `~/.ssh/github.com`.

1. **Create a Dedicated Key**
    ```shell
    ssh-keygen -t ed25519 -a 100 -C "vlutz@myserver" -f ~/.ssh/myserver
    ```

2. **Install the Public Key**
   - For a server:
     ```shell
     ssh-copy-id -i "$HOME/.ssh/myserver.pub" vlutz@myserver.example.com
     ```
   - For GitLab or another Git host, add `~/.ssh/myserver.pub` in the service's SSH key settings.

3. **Add a Host Entry under `~/.ssh/config.d/`** (included automatically by `~/.ssh/config` and preserved across `make ssh`)
    ```shell
    mkdir -p ~/.ssh/config.d
    chmod 700 ~/.ssh/config.d
    cat <<'EOF' > ~/.ssh/config.d/myserver.conf
    Host myserver
        HostName myserver.example.com
        User vlutz
        IdentityFile ~/.ssh/myserver
        IdentitiesOnly yes
        AddKeysToAgent yes
        UseKeychain yes
    EOF
    chmod 600 ~/.ssh/config.d/myserver.conf
    ```
