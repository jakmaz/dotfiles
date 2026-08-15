#!/usr/bin/env nu

# Dotfiles Symlink Setup Script
# Links configuration directories and files to their expected destinations.

def link-item [src_name: string, dst_expr: string, dotfiles: string] {
    let src_path = ($"($dotfiles)/($src_name)")
    let dst_path = ($dst_expr | path expand)

    if not ($src_path | path exists) {
        print $"⚠️  Skipping ($src_name): source does not exist at ($src_path)"
        return
    }

    mkdir ($dst_path | path dirname)

    # Safely handle existing destination (unlink symlink or remove real file/dir), then link
    bash -c $"if [ -L '($dst_path)' ]; then unlink '($dst_path)'; elif [ -e '($dst_path)' ]; then rm -rf '($dst_path)'; fi; ln -s '($src_path)' '($dst_path)'"

    print $"✓ Linked ($src_name) -> ($dst_expr)"
}

def main [] {
    let dotfiles = ($env.FILE_PWD)

    let mappings = [
        [src, dst];
        ["agents",       "~/.agents"]
        ["atuin",        "~/.config/atuin"]
        ["ghostty",      "~/.config/ghostty"]
        ["hammerspoon",  "~/.config/hammerspoon"]
        ["kanata",       "~/.config/kanata"]
        ["nushell",      "~/.config/nushell"]
        ["nvim",         "~/.config/nvim"]
        ["opencode",     "~/.config/opencode"]
        ["rumdl",        "~/.config/rumdl"]
        ["sesh",         "~/.config/sesh"]
        ["sketchybar",   "~/.config/sketchybar"]
        ["tmux",         "~/.config/tmux"]
        ["yazi",         "~/.config/yazi"]
        ["zellij",       "~/.config/zellij"]
        ["aerospace",    "~/.config/aerospace"]
        ["karabiner",    "~/.config/karabiner"]
        ["yabai",        "~/.config/yabai"]
        ["cmux",         "~/.config/cmux"]
        ["gitconfig",    "~/.gitconfig"]
        ["zshrc",        "~/.zshrc"]
        ["bunfig.toml",  "~/.bunfig.toml"]
    ]

    print "🔗 Linking configuration files and directories...\n"

    for $row in $mappings {
        link-item $row.src $row.dst $dotfiles
    }

    # Link scripts to ~/.local/bin
    let local_bin = ("~/.local/bin" | path expand)
    mkdir $local_bin

    let script_files = (ls ($"($dotfiles)/scripts") | where type == 'file' | get name)
    print "\n🛠️  Linking CLI scripts to ~/.local/bin/...\n"
    for $script in $script_files {
        let script_name = ($script | path basename)
        let target_script = ($"($local_bin)/($script_name)")

        # Ensure executable
        run-external "chmod" "+x" $script

        bash -c $"if [ -L '($target_script)' ]; then unlink '($target_script)'; elif [ -e '($target_script)' ]; then rm -f '($target_script)'; fi; ln -s '($script)' '($target_script)'"

        print $"✓ Linked script ($script_name) -> ~/.local/bin/($script_name)"
    }

    print "\n🎉 All dotfiles linked successfully!"
}
