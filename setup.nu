#!/usr/bin/env nu

# Dotfiles Symlink Setup Script
# Links configuration directories and files to their expected destinations.

def link-item [src_name: string, dst_expr: string, dotfiles: string] {
    let src_path = ($"($dotfiles)/($src_name)" | path expand)
    let dst_path = ($dst_expr | str replace "~" $env.HOME)

    if not ($src_path | path exists) {
        print $"⚠️  Skipping ($src_name): source does not exist at ($src_path)"
        return
    }

    if ($src_path == $dst_path) {
        print $"⚠️  Skipping ($src_name): source and destination are identical"
        return
    }

    mkdir ($dst_path | path dirname)

    # Safely remove existing destination and create symlink (-n prevents following symlinks to dirs)
    bash -c $"rm -rf '($dst_path)' 2>/dev/null || true; ln -sfn '($src_path)' '($dst_path)'"

    print $"✓ Linked ($src_name) -> ($dst_expr)"
}

def main [] {
    let dotfiles = ("." | path expand)

    let mappings = [
        [src, dst];
        ["agents",       "~/.agents"]
        ["agents/AGENTS.md", "~/.codex/AGENTS.md"]
        ["atuin",        "~/.config/atuin"]
        ["hammerspoon",  "~/.config/hammerspoon"]
        ["kanata",       "~/.config/kanata"]
        ["nushell",      "~/.config/nushell"]
        ["nvim",         "~/.config/nvim"]
        ["opencode",     "~/.config/opencode"]
        ["pandoc/templates/swiss.typ", "~/.local/share/pandoc/templates/swiss.typ"]
        ["raycast/scripts", "~/.config/raycast/scripts"]
        ["rex",          "~/.config/rex"]
        ["rumdl",        "~/.config/rumdl"]
        ["sesh",         "~/.config/sesh"]
        ["sketchybar",   "~/.config/sketchybar"]
        ["tmux",         "~/.config/tmux"]
        ["yazi",         "~/.config/yazi"]
        ["zellij",       "~/.config/zellij"]
        ["aerospace",    "~/.config/aerospace"]
        ["karabiner",    "~/.config/karabiner"]
        ["yabai",        "~/.config/yabai"]
        ["zed",          "~/.config/zed"]
        ["gitconfig",    "~/.gitconfig"]
        ["gitignore",    "~/.gitignore"]
        ["zshrc",        "~/.zshrc"]
        ["bunfig.toml",  "~/.bunfig.toml"]
    ]

    print "🔗 Linking configuration files and directories...\n"

    for $row in $mappings {
        link-item $row.src $row.dst $dotfiles
    }

    # Link scripts to ~/.local/bin
    let local_bin = ("~/.local/bin" | str replace "~" $env.HOME)
    mkdir $local_bin

    let script_files = (ls ($"($dotfiles)/scripts") | where type == 'file' | get name)
    print "\n🛠️  Linking CLI scripts to ~/.local/bin/...\n"
    for $script in $script_files {
        let script_name = ($script | path basename)
        let target_script = ($"($local_bin)/($script_name)")

        # Ensure executable
        run-external "chmod" "+x" $script

        bash -c $"rm -f '($target_script)' 2>/dev/null || true; ln -sfn '($script)' '($target_script)'"

        print $"✓ Linked script ($script_name) -> ~/.local/bin/($script_name)"
    }

    print "\n🎉 All dotfiles linked successfully!"
}
