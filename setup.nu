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

def ensure-agents-dirs []: nothing -> nothing {
    let agents_dir = ($nu.home-dir | path join '.agents')
    if ($agents_dir | path type) == 'symlink' {
        rm $agents_dir
    }

    let skills_dir = ($agents_dir | path join 'skills')
    if ($skills_dir | path type) == 'symlink' {
        rm $skills_dir
    }

    mkdir $skills_dir
}

def link-custom-skills [dotfiles: string]: nothing -> nothing {
    let skills_root = ($dotfiles | path join 'agents' 'skills')
    if not ($skills_root | path exists) {
        return
    }

    let custom_skills = (ls $skills_root | where type == 'dir' | get name)
    let claude_installed = ($nu.home-dir | path join '.claude' | path exists)

    print "\n🤖 Linking custom agent skills...\n"
    for $skill_dir in $custom_skills {
        let skill_name = ($skill_dir | path basename)
        link-item $"agents/skills/($skill_name)" $"~/.agents/skills/($skill_name)" $dotfiles
        if $claude_installed {
            link-item $"agents/skills/($skill_name)" $"~/.claude/skills/($skill_name)" $dotfiles
        }
    }
}

def restore-locked-skills [dotfiles: string]: nothing -> nothing {
    let lock_path = ($dotfiles | path join 'agents' '.skill-lock.json')
    if not ($lock_path | path exists) {
        return
    }

    let lock = (open --raw $lock_path | from json)
    let locked_skills = ($lock.skills? | default {} | transpose name entry)
    let missing = (
        $locked_skills
        | where {|row| not ($nu.home-dir | path join '.agents' 'skills' $row.name | path exists) }
    )

    if ($missing | is-empty) {
        print "\n✓ All locked global skills already installed"
        return
    }

    if (which bunx | is-empty) {
        print "\n⚠️  Skipping locked skills restore: bunx is not installed"
        return
    }

    let selected_agents = ($lock.lastSelectedAgents? | default [])
    let agent_flags = if ($selected_agents | is-not-empty) {
        ['-a' ...$selected_agents]
    } else {
        []
    }

    print $"\n📦 Restoring ($missing | length) global skill(s) from .skill-lock.json...\n"
    for $row in $missing {
        let name = $row.name
        let entry = $row.entry
        let source = if ($entry.sourceType? == 'github') {
            $entry.source? | default ($entry.sourceUrl? | default '')
        } else {
            $entry.sourceUrl? | default ($entry.source? | default '')
        }

        if ($source | is-empty) {
            print $"⚠️  Skipping ($name): missing source in .skill-lock.json"
            continue
        }

        let upstream_name = ($entry.skillName? | default $name)
        let rename_flags = if $upstream_name != $name { ['--rename' $name] } else { [] }
        let args = ['skills' 'add' $source '-g' '-s' $upstream_name '--full-depth' ...$agent_flags ...$rename_flags '-y']

        let result = (do {
            hide-env -i XDG_STATE_HOME
            ^bunx ...$args | complete
        })

        if $result.exit_code == 0 {
            print $"✓ Restored ($name)"
        } else {
            print $"⚠️  Failed to restore ($name): ($result.stderr | str trim)"
        }
    }
}

def main [--skip-skills] {
    let dotfiles = ("." | path expand)

    ensure-agents-dirs

    let mappings = [
        [src, dst];
        ["agents/AGENTS.md",        "~/.agents/AGENTS.md"]
        ["agents/AGENTS.md",        "~/.codex/AGENTS.md"]
        ["agents/mcp.json",         "~/.agents/mcp.json"]
        ["agents/.skill-lock.json", "~/.agents/.skill-lock.json"]
        ["atuin",        "~/.config/atuin"]
        ["hammerspoon",  "~/.config/hammerspoon"]
        ["kanata",       "~/.config/kanata"]
        ["nushell",      "~/.config/nushell"]
        ["nvim",         "~/.config/nvim"]
        ["opencode",     "~/.config/opencode"]
        ["typst/packages/local/jakmaz", "~/Library/Application Support/typst/packages/local/jakmaz"]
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

    link-custom-skills $dotfiles
    if not $skip_skills {
        restore-locked-skills $dotfiles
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
