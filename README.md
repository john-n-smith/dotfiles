# dotfiles

## macOS restore

### 1. Keyboard
- If using a PC keyboard: System Settings > Keyboard > Change Keyboard Type
- In System Settings > Keyboard, turn Keyboard Navigation on

### 2. Install Homebrew and packages
- `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"` (installs xcode, which installs git)
- `brew install awsebcli colima docker docker-buildx fzf gpg node pinentry-mac rclone zsh-syntax-highlighting`

### 3. Restore SSH key
- `mkdir ~/.ssh`
- `chmod 0700 ~/.ssh`
- `pbpaste > ~/.ssh/id_rsa`
- `chmod 0600 ~/.ssh/id_rsa`
- `ssh -T git@github.com` - test
- `ssh-add -K` - make use of ssh-agent to store passphrase in KeyChain

### 4. Import PGP key
- `pbpaste | gpg --import` - import private key
- `gpg --list-secret-keys --keyid-format LONG` - list keys
- `echo "pinentry-program /usr/local/bin/pinentry-mac" >> ~/.gnupg/gpg-agent.conf`
- `killall gpg-agent`
- `echo "test" | gpg --clearsign` - test

#### Git commit signing

Git signs commits with SSH. Restore the public key alongside the private key.
If the public key is missing, run `ssh-keygen -y -f ~/.ssh/id_rsa > ~/.ssh/id_rsa.pub`.

Add the following entry to `~/.ssh/allowed_signers` to verify your own commits.
Replace the placeholder with the contents of `~/.ssh/id_rsa.pub`.

```text
john@skinandme.com <public key>
```

### 5. Check out and link dotfiles

Keep the Mac checkout outside Harbour's writable workspace.
Use `~/git/john-n-smith/dotfiles` for development.
Review changes before you pull them into `~/dotfiles`.

```sh
git clone https://github.com/john-n-smith/dotfiles.git ~/dotfiles
mkdir -p ~/.config/rclone
ln -s ~/dotfiles/.gitattributes ~/.gitattributes
ln -s ~/dotfiles/.gitconfig ~/.gitconfig
ln -s ~/dotfiles/.zprofile ~/.zprofile
ln -s ~/dotfiles/.zshrc ~/.zshrc
ln -s ~/dotfiles/ssh/config ~/.ssh/config
ln -s ~/dotfiles/rclone/rclone.conf ~/.config/rclone/rclone.conf
ln -s ~/dotfiles/scripts/harbour-signing.sh ~/.ssh/harbour-signing.sh
```

#### Harbour signing

Use the existing `harbour` Colima profile with `vm_forward_ssh_agent` enabled.
If the VM already uses another agent, finish active sessions and run `colima stop -p harbour` on the Mac.

Run `harbour shell` on the Mac. The wrapper loads the matching key into a dedicated agent.
It checks that the Mac agent and the VM each report only that key.
The wrapper sets no expiry. Closing the shell leaves the key available to the VM.

In the VM, check the fingerprint with `ssh-add -l`. Configure your Git name and email before enabling signing.

```sh
git config --global user.signingkey "key::$(ssh-add -L)"
git config --global gpg.format ssh
git config --global commit.gpgsign true
```

### 6. Sync files
Documents and Desktop are synced via iCloud Drive. `~/git` is synced using rclone.

It's probably quickest to check out all repos using git, then use the following steps to get any changes that weren't committed.

- Fetch client secret from https://console.cloud.google.com/apis/credentials
- Set client secret in `~/.config/rclone/rclone.conf`
- Fetch a token, follow guided steps from `rclone config`
- `rclone sync johnsmith.io-google-drive:current /Users/john/git --links --progress --checksum --fast-list --transfers=40 --checkers=40 --drive-chunk-size=1M --max-backlog 200000`
 
### 7. Configure iTerm
- Install Inconsolata-g from https://github.com/chrissimpkins/codeface/tree/master/fonts/inconsolata-g
- iTerm > Settings > General > Preferences
- Load preferences from `~/dotfiles/iterm`
- Save changes to the folder when iTerm quits
