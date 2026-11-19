if status is-interactive
    set -g fish_greeting

    # Prompt & command-line text colors (cursor color #59e1e3, pure white #ffffff text)
    #    set -g fish_color_cwd 59e1e3
    #    set -g fish_color_normal ffffff
    #    set -g fish_color_command ffffff
    #    set -g fish_color_param ffffff
    #    set -g fish_color_quote ffffff
    #    set -g fish_color_redirection ffffff
    #    set -g fish_color_end ffffff
    #    set -g fish_color_operator ffffff
    #    set -g fish_color_escape ffffff

    alias c='clear'

    alias f='fastfetch -c ~/.config/fastfetch/big.jsonc'
    alias fc='clear&&fastfetch -c ~/.config/fastfetch/big.jsonc'
    alias fm='fastfetch -c ~/.config/fastfetch/minimal.jsonc'
    alias fmc='clear&&fastfetch -c ~/.config/fastfetch/minimal.jsonc'

    alias n='source ~/.config/fish/config.fish'

    alias rebuild='sudo nixos-rebuild switch --flake /etc/nixos'
    alias package='sudo nvim /etc/nixos/home.nix'
    alias home='sudo nvim /etc/nixos/home.nix'

    alias cr='cargo run'
    alias cc='cargo check'

    alias agy='agy --dangerously-skip-permissions'

    alias rust="cd ~/Projects/Rust-Code/"
    alias backup="cd ~/Projects/NixOs_Config_file-Cosmicguy42/"

    alias dom='emacs -nw'
end
