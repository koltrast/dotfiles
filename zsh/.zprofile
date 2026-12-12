# Only run on macOS

if [[ "$OSTYPE" == "darwin"* ]]; then
	# Initialize Homebrew on both Apple Silicon and Intel Macs.
	if [[ -x /opt/homebrew/bin/brew ]]; then
		eval "$(/opt/homebrew/bin/brew shellenv)"
	elif [[ -x /usr/local/bin/brew ]]; then
		eval "$(/usr/local/bin/brew shellenv)"
	fi
	export XDG_RUNTIME_DIR="$HOME"/Library/Caches/TemporaryItems
fi

# Only run these on Ubuntu and Fedora

# if [[ $(grep -E "^(ID|NAME)=" /etc/os-release | grep -Eq "ubuntu|fedora")$? == 0 ]]; then
# 	# needed for brew to work
# 	eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
# fi

export XDG_CONFIG_HOME="$HOME"/.config
