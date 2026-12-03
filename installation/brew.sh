#!/usr/bin/env bash

# Install command-line tools using Homebrew.

# First, install homebrew if it's not already installed.
if ! which brew > /dev/null; then
	echo "Installing homebrew..."
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make sure we’re using the latest Homebrew.
brew update

# Upgrade any already-installed formulae.
brew upgrade

# Save Homebrew’s installed location.
BREW_PREFIX=$(brew --prefix)

# Install a modern version of Bash.
brew install bash
brew install bash-completion@2

# Switch to using brew-installed bash as default shell.
if ! fgrep -q "${BREW_PREFIX}/bin/bash" /etc/shells; then
	echo "${BREW_PREFIX}/bin/bash" | sudo tee -a /etc/shells;
	chsh -s "${BREW_PREFIX}/bin/bash";
fi;

# Install more recent versions of some macOS tools.
brew install vim
brew install grep
brew install openssh
brew install screen
brew install php
brew install gmp

# Install git and git Large File System.
brew install git
brew install git-lfs
git lfs install

# Install jq to manipulate json objects from the command line.
brew install jq

# Install lcov, a tool which provides information about what parts of a program
# are actually covered while running a particular test case.
brew install lcov

# Install fzf and its keybindings for fuzzy completion.
brew install fzf
$(brew --prefix)/opt/fzf/install

# Install ripgrep for recursively searching directories with a regex patterns.
brew install ripgrep
# fzf is configured to use ripgrep in the .bash_config dotfile.

# Install swift-format, the official Apple CLI tool for formatting swift code.
brew install swift-format

# Install Nick Lockwood's swiftformat, a CLI tool for formatting swift code.
brew install swiftformat

# Install the Flutter SDK.
brew install --cask flutter

# Install Alacritty, a GPU-accelerated terminal emulator.
brew install --q alacritty --no-quarantine

# Install Amethyst, a window manager for macOS.
brew install --cask amethyst

# Install Flycut, a paste history manager.
brew install --cask flycut

# Install tmux, a terminal multiplexer.
brew install tmux

# Install swiftlint, a Swift tool to enforce coding style and conventions.
brew install swiftlint

# Install yarn, a software packaging system.
brew install yarn

# Install proxyman, an HTTP debugging proxy app.
brew install --cask proxyman

# Install postman, a collaboration platform for API development.
brew install --cask postman

# Install pre-commit, a git hooks manager.
brew install pre-commit

# Install GitHub CLI, a terminal tool to interact with GitHub
brew install gh

# Install rbenv to manage Ruby versions, and Python 3.11.
brew install rbenv
brew install python@3.11

# Install Node, nvm to manage its versions, and pnpm.
brew install node
brew install nvm
brew install pnpm

# Install uv and pipx to install Python CLI tools in isolated environments.
brew install uv
brew install pipx

# Install image and diagram tools.
brew install imagemagick
brew install ghostscript
brew install graphviz

# Install iOS development tools.
brew install fastlane
brew install swiftgen
brew install periphery
brew install mint
brew install xcsift
brew install facebook/fb/idb-companion
pipx install fb-idb
brew install mihaelamj/tap/cupertino

# Install the Atlassian CLI, used by the Jira agent skills.
brew install atlassian/acli/acli

# Install other apps.
brew install --cask google-chrome
brew install --cask wispr-flow
brew install --cask sf-symbols

# Install Claude Code.
if ! command -v claude &> /dev/null; then
	curl -fsSL https://claude.ai/install.sh | bash
fi

# Remove outdated versions from the cellar.
brew cleanup
