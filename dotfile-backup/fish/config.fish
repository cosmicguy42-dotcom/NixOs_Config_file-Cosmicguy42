if status is-interactive
    set -g fish_greeting
    set -gx EDITOR nvim
    set -gx VISUAL nvim
    set -gx CLICOLOR 1
    set -gx LESS '-R'
    set -gx GCC_COLORS 'error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

    if type -q dircolors
        set -gx LS_COLORS (string replace -r "^LS_COLORS='(.*)';\$" '$1' -- (dircolors -b)[1])
    end

    if type -q bat; and type -q col
        set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
        set -gx MANROFFOPT "-c"
    end

    if type -q starship
        starship init fish | source
    end

    alias c='clear'
    alias nv='nvim'

    alias f='fastfetch'
    alias fc='clear&&fastfetch'

    alias fr="rust-fetch"
    alias frc="clear&&rust-fetch"

    alias n='source ~/.config/fish/config.fish'

    alias rebuild='sudo nixos-rebuild switch --flake /etc/nixos'
    alias package='sudo nvim /etc/nixos/home.nix'

    alias cr='cargo run'
    alias cc='cargo check'

    alias agy='agy --dangerously-skip-permissions'

    alias rust="cd ~/Programming/Rust-Code/"
    alias cwm="cd ~/.config/chadwm/"

    alias ls='ls -l --color=auto'
    alias la='ls -la --color=auto'
    alias grep='grep --color=auto'
end
