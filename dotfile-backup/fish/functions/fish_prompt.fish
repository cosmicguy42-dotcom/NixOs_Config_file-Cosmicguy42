function fish_prompt
    set -l last_status $status

    # 1. Current directory (matches Kitty cursor color #59e1e3)
    set_color --bold '#59e1e3'
    echo -n (prompt_pwd)
    set_color normal

    # 2. Single pure-Fish upward pass for Git & project markers (zero subshells)
    set -l git_dir ""
    set -l has_rust 0
    set -l has_nix 0
    set -l has_py 0
    set -l has_c 0
    set -l has_node 0
    set -l has_go 0
    set -l has_docker 0

    set -l dir $PWD
    while test -n "$dir" -a "$dir" != "/"
        if test -z "$git_dir" -a -e "$dir/.git"
            set git_dir "$dir/.git"
        end
        test -e "$dir/Cargo.toml"; and set has_rust 1
        test -e "$dir/flake.nix" -o -e "$dir/default.nix" -o -e "$dir/shell.nix"; and set has_nix 1
        test -e "$dir/pyproject.toml" -o -e "$dir/requirements.txt"; and set has_py 1
        test -e "$dir/CMakeLists.txt" -o -e "$dir/Makefile"; and set has_c 1
        test -e "$dir/package.json"; and set has_node 1
        test -e "$dir/go.mod"; and set has_go 1
        test -e "$dir/Dockerfile" -o -e "$dir/docker-compose.yml" -o -e "$dir/compose.yaml"; and set has_docker 1
        set dir (path dirname "$dir")
    end

    # Also detect workspace folders containing Rust/Nix/Python/C files or sub-crates
    if test $has_rust -eq 0
        set -l rs_files *.rs */Cargo.toml
        test -n "$rs_files"; and set has_rust 1
    end
    if test $has_nix -eq 0
        set -l nix_files *.nix
        test -n "$nix_files"; and set has_nix 1
    end

    # 3. Git / GitHub / GitLab branch (pure-Fish file reads when .git is a directory)
    if test -n "$git_dir"
        set -l branch ""
        set -l git_icon \ue725 # 

        if test -f "$git_dir/HEAD"
            read -l head < "$git_dir/HEAD"
            set branch (string replace 'ref: refs/heads/' '' -- "$head")
            if test "$branch" = "$head"
                set branch (string sub -l 7 -- "$head")
            end
            if test -f "$git_dir/config"
                if string match -q '*github.com*' < "$git_dir/config"
                    set git_icon \uf09b # 
                else if string match -q '*gitlab*' < "$git_dir/config"
                    set git_icon \uf296 # 
                end
            end
        else
            # Fallback for git worktrees / submodules
            set branch (command git symbolic-ref --short HEAD 2>/dev/null; or command git rev-parse --short HEAD 2>/dev/null)
        end

        if test -n "$branch"
            set_color magenta
            echo -n " $git_icon $branch"
            set_color normal
        end
    end

    # 4. Minimal language/tool logos
    if test $has_rust -eq 1
        set_color '#dea584'
        echo -n " "\ue7a8 # 
    end
    if test $has_nix -eq 1
        set_color cyan
        echo -n " "\uf313 # 
    end
    if test $has_py -eq 1 -o -n "$VIRTUAL_ENV"
        set_color yellow
        echo -n " "\ue73c # 
    end
    if test $has_c -eq 1
        set_color blue
        echo -n " "\ue61e # 
    end
    if test $has_node -eq 1
        set_color green
        echo -n " "\ue718 # 
    end
    if test $has_go -eq 1
        set_color cyan
        echo -n " "\ue627 # 
    end
    if test $has_docker -eq 1
        set_color brblue
        echo -n " "\uf308 # 
    end
    set_color normal

    # 5. Prompt symbol (Kitty cursor color #59e1e3 on success, red on error)
    if test $last_status -eq 0
        set_color '#59e1e3'
    else
        set_color red
    end
    echo -n ' ❯ '
    set_color '#ffffff'
end
