install:
	bash bootstrap.sh

brew-dump:
	brew bundle dump --file=Brewfile --force

brew-install:
	brew bundle install --file=Brewfile

.PHONY: sync-rex
sync-rex:
	bash rex/setup.sh

sync-symlinks:
	bash rex/setup.sh --offline
	mkdir -p ~/.config/wezterm
	ln -sf $(PWD)/wezterm.lua ~/.config/wezterm/wezterm.lua
	mkdir -p ~/.config/ghostty
	ln -sf $(PWD)/ghostty/config ~/.config/ghostty/config
	ln -sf $(PWD)/tmux.conf ~/.tmux.conf
	ln -sf $(PWD)/aliases ~/.aliases
	ln -sf $(PWD)/gitconfig ~/.gitconfig
	@for git_config_file in gitconfig.local gitconfig-work; do \
		if [ -f "$(PWD)/$$git_config_file" ]; then \
			ln -sf "$(PWD)/$$git_config_file" "$$HOME/.$$git_config_file"; \
		fi; \
	done
	ln -sf $(PWD)/tool-versions ~/.tool-versions
	mkdir -p ~/.config/fish/functions/
	ln -sf $(PWD)/fish/config.fish ~/.config/fish/config.fish
	ln -sf $(PWD)/fish/fish_variables ~/.config/fish/fish_variables
	ln -sf $(PWD)/fish/functions/fish_promt.fish ~/.config/fish/functions/fish_promt.fish
	ln -sf $(PWD)/fish/functions/fish_user_key_bindings.fish ~/.config/fish/functions/fish_user_key_bindings.fish

nvim-configure:
	rm -rf nvim/plugin || exit 0
	rm -rf ~/.local/share/nvim || exit 0
	rm -rf ~/.config/nvim || exit 0
	mkdir -p ~/.config
	ln -snf $(PWD)/nvim ~/.config/nvim
	@echo "Configured Neovim (full) at ~/.config/nvim"

nvim-configure-minimal:
	rm -rf nvim/plugin || exit 0
	rm -rf nvim12/plugin || exit 0
	rm -rf ~/.local/share/nvim || exit 0
	rm -rf ~/.config/nvim || exit 0
	mkdir -p ~/.config
	ln -snf $(PWD)/nvim12 ~/.config/nvim
	@echo "Configured Neovim (minimal) at ~/.config/nvim"

nvim-status:
	@if [ -L ~/.config/nvim ]; then \
		echo "Current Neovim config: $$(readlink ~/.config/nvim)"; \
	else \
		echo "Neovim not configured"; \
	fi

install-tmux-plugin-manager:
	@if [ -d "$$HOME/.tmux/plugins/tpm" ]; then \
		echo "[ok]    TPM already installed"; \
	else \
		mkdir -p "$$HOME/.tmux/plugins" && \
		git clone https://github.com/tmux-plugins/tpm "$$HOME/.tmux/plugins/tpm" && \
		echo "[ok]    TPM installed"; \
	fi
	@echo "[info]  Installing TPM plugins..."
	@"$$HOME/.tmux/plugins/tpm/bin/install_plugins"
	@echo "[ok]    TPM plugins installed"

set-default-shell:
	@FISH_PATH=$$(command -v fish 2>/dev/null) && \
	if [ -z "$$FISH_PATH" ]; then \
		echo "[warn]  fish not found, skipping"; \
	else \
		if ! grep -qF "$$FISH_PATH" /etc/shells; then \
			echo "[info]  Adding fish to /etc/shells..."; \
			echo "$$FISH_PATH" | sudo tee -a /etc/shells; \
		fi; \
		if [ "$$SHELL" != "$$FISH_PATH" ]; then \
			echo "[info]  Setting fish as default shell..."; \
			chsh -s "$$FISH_PATH"; \
			echo "[ok]    Default shell changed to fish — re-login to apply"; \
		else \
			echo "[ok]    Fish is already the default shell"; \
		fi; \
	fi
