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
- `mkdir ~/git ~/git/john-n-smith`
- `git clone https://github.com/john-n-smith/dotfiles.git ~/git/john-n-smith/dotfiles`
- ```
  ln -s ~/git/john-n-smith/dotfiles/.gitattributes ~/.gitattributes \
  && ln -s ~/git/john-n-smith/dotfiles/.gitconfig ~/.gitconfig \
  && ln -s ~/git/john-n-smith/dotfiles/.zprofile ~/.zprofile \
  && ln -s ~/git/john-n-smith/dotfiles/.zshrc ~/.zshrc \
  && ln -s ~/git/john-n-smith/dotfiles/ssh/config ~/.ssh/config \
  && ln -s ~/git/john-n-smith/dotfiles/rclone/rclone.conf ~/.config/rclone/rclone.conf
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
- Load preferences from `~/git/john-n-smith/dotfiles/iterm`
- Save changes to the folder when iTerm quits
