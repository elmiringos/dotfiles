function fish_user_key_bindings
    # Keep these keys available to Vim and fzf when they own the terminal.
    set -l rex_cli '/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex'
    if set -q REX_BLOCK; and not set -q TMUX; and test -x "$rex_cli"
        for mode in default insert
            bind -M $mode ctrl-h "'$rex_cli' focus left --wrap"
            bind -M $mode ctrl-j "'$rex_cli' focus down --wrap"
            bind -M $mode ctrl-k "'$rex_cli' focus up --wrap"
            bind -M $mode ctrl-l "'$rex_cli' focus right --wrap"
        end
    end
end
