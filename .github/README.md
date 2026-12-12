# My Dotfiles

It's time to give my dot files a home. This is it.

## Setup

I'm using the [pattern] outlined in hacker news a few years ago where `$HOME`
is the git work tree and the repository is placed in a hidden directory.

The following clones the dotfiles over HTTPS, populates `$HOME`, and installs
[bash-it], oh-my-zsh, zsh-syntax-highlighting, and [tpm] for [tmux]. Where
rustup and SoftHSM are installed, it also adds rust-analyzer and creates the
SoftHSM token used for Fabric development. Pushing changes needs an SSH key
with access to the repository.

```sh
git clone --bare https://github.com/sykesm/dotfiles "$HOME/.dotfiles"
alias dotfiles='git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME"'
dotfiles config --local status.showUntrackedFiles no
dotfiles config --local core.excludesFile "$HOME/.dot-gitignore"
dotfiles config --local remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
dotfiles fetch origin && dotfiles branch -u origin/master
dotfiles checkout -f # destroys any local changes
. "$HOME/.config/shell/dotfiles.sh" # swap the alias for the guarded function

if [ ! -d ~/.bash_it ]; then
    git clone --depth=1 https://github.com/Bash-it/bash-it.git ~/.bash_it
    ~/.bash_it/install.sh --silent --no-modify-config
    echo 'bash-it enable completion ssh terraform tmux xterm; bash-it disable completion aliases' | bash -i
fi

if [ ! -d ~/.oh-my-zsh ]; then
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
fi

if [ ! -d ~/.zsh-syntax-highlighting ]; then
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.zsh-syntax-highlighting
fi

if [ ! -d ~/.config/tmux/plugins/tpm ]; then
    git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
    ~/.config/tmux/plugins/tpm/bin/install_plugins
fi

# rustup from Homebrew (macOS) or rustup.rs (Linux)
if command -v rustup >/dev/null; then
    rustup default stable
    rustup component add rust-analyzer
fi

# The SoftHSM token for Fabric, using the config that matches $HOME
if command -v softhsm2-util >/dev/null && [ ! -d "$HOME/.tokens" ]; then
    mkdir -p "$HOME/.tokens"
    SOFTHSM2_CONF="$HOME/.config/softhsm2/$(echo "${HOME#/}" | tr '[:upper:]/' '[:lower:]-').conf" \
        softhsm2-util --init-token --slot 0 --label "ForFabric" --so-pin 1234 --pin 98765432
fi
```

If the repo is private, clone over SSH instead. When the key is in a file
rather than loaded into the agent, `GIT_SSH_COMMAND` can point to it.

```sh
GIT_SSH_COMMAND="ssh -i $HOME/.ssh/id_rsa_deploy" git clone --bare git@github.com:sykesm/dotfiles "$HOME/.dotfiles"
```

## cloud-init

The following is an outline of a cloud-init based setup for a development box.
The keys have been removed and need to be replaced with the appropriate
material.

```yaml
#cloud-config
# vim: syntax=yaml

growpart:
  mode: auto
  devices: ['/']
  ignore_growroot_disabled: false

packages:
- build-essential
- bzr
- ca-certificates
- clang
- curl
- direnv
- dnsutils
- docker.io
- git
- git-crypt
- grc
- htop
- jq
- libltdl-dev
- libprotobuf-dev
- libtool
- less
- locales
- man-db
- mosh
- ncat
- nmap
- openssh-server
- pkg-config
- protobuf-compiler
- rsync
- shellcheck
- silversearcher-ag
- socat
- softhsm2
- sudo
- tig
- tmux
- tree
- universal-ctags
- unzip
- vim
- wget
- zip
- zsh
package_update: true
package_upgrade: true
package_reboot_if_required: true

ssh_deletekeys: true
ssh_keys:
  ecdsa_private: |
    -----BEGIN EC PRIVATE KEY-----
    ...
    -----END EC PRIVATE KEY-----
  ecdsa_public: ecdsa-sha2-nistp256 ...
  ed25519_private: |
    -----BEGIN OPENSSH PRIVATE KEY-----
    ...
    -----END OPENSSH PRIVATE KEY-----
  ed25519_public: ssh-ed25519 ...
  rsa_private: |
    -----BEGIN RSA PRIVATE KEY-----
    ...
    -----END RSA PRIVATE KEY-----
  rsa_public: ssh-rsa ...

timezone: America/New_York

users:
- name: root
  ssh_authorized_keys:
  - ssh-rsa ...
- name: sykesm
  gecos: Matthew Sykes
  lock_passwd: false
  # If a password login is required, use mkpasswd --method=SHA-512 --rounds=4096 to create the hash
  # passwd: $6$rounds=4096$...$...
  shell: /bin/bash
  sudo: ALL=(ALL) NOPASSWD:ALL
  ssh_authorized_keys:
  - ssh-rsa ...
  uid: 1000

write_files:
- path: /etc/profile.d/golang.sh
  permissions: '0644'
  content: |
    export PATH=$PATH:/usr/local/go/bin

runcmd:
- usermod -a -G docker,sudo sykesm
- locale-gen en_US.UTF-8
- update-locale LANG=en_US.UTF-8
- |
    # Go and Neovim from their release tarballs, for this machine's architecture
    case $(uname -m) in
        x86_64) go_arch=amd64 nvim_arch=x86_64 ;;
        aarch64) go_arch=arm64 nvim_arch=arm64 ;;
    esac
    curl -fsSL "https://go.dev/dl/go1.27.5.linux-${go_arch}.tar.gz" | tar -C /usr/local -xzf -
    curl -fsSL "https://github.com/neovim/neovim/releases/download/stable/nvim-linux-${nvim_arch}.tar.gz" | tar -C /opt -xzf -
    ln -sf "/opt/nvim-linux-${nvim_arch}/bin/nvim" /usr/local/bin/nvim
- |
    sudo -H -u sykesm bash <<'EOF'
    #!/bin/bash

    set -eu -o pipefail
    set -x

    # GitHub's current SSH host keys, fetched over HTTPS from GitHub itself
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    curl -fsSL https://api.github.com/meta \
        | jq -r '.ssh_keys[] | "github.com " + .' >> "$HOME/.ssh/known_hosts"

    git clone --bare https://github.com/sykesm/dotfiles "$HOME/.dotfiles"
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" config --local status.showUntrackedFiles no
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" config --local core.excludesFile "$HOME/.dot-gitignore"
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" config --local remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" fetch origin
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" branch -u origin/master
    git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME" checkout -f

    if [ ! -d ~/.bash_it ]; then
        git clone --depth=1 https://github.com/Bash-it/bash-it.git ~/.bash_it
        ~/.bash_it/install.sh --silent --no-modify-config
        echo 'bash-it enable completion ssh terraform tmux xterm; bash-it disable completion aliases' | bash -i
    fi

    if [ ! -d ~/.oh-my-zsh ]; then
        git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
    fi

    if [ ! -d ~/.zsh-syntax-highlighting ]; then
        git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.zsh-syntax-highlighting
    fi

    if [ ! -d ~/.config/tmux/plugins/tpm ]; then
        git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
        ~/.config/tmux/plugins/tpm/bin/install_plugins
    fi

    mkdir -p "$HOME/.tokens"
    SOFTHSM2_CONF="$HOME/.config/softhsm2/home-sykesm.conf" \
        softhsm2-util --init-token --slot 0 --label "ForFabric" --so-pin 1234 --pin 98765432

    curl --proto '=https' --tlsv1.3 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
    source "$HOME/.cargo/env"
    rustup component add rust-analyzer
    EOF
```

The required vim plugins will be installed on first use.

[pattern]: https://news.ycombinator.com/item?id=11070797
[bash-it]: https://github.com/Bash-it/bash-it
[tpm]: https://github.com/tmux-plugins/tpm
[tmux]: https://github.com/tmux/tmux
