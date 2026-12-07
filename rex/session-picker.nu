#!/usr/bin/env nu

# Rex's clean shell environment does not include Homebrew on PATH.
$env.PATH = ($env.PATH | append '/opt/homebrew/bin' | uniq)

def 'main list' [source: string]: nothing -> string {
    let result = match $source {
        'find' => { ^fd --hidden --max-depth 2 --type d --exclude .Trash --print0 . $nu.home-dir | complete }
        'zoxide' => { ^zoxide query --list | complete }
        _ => { error make {msg: $'Unknown directory source: ($source)'} }
    }
    if $result.exit_code != 0 {
        error make {msg: ($result.stderr | str trim)}
    }
    let paths = if $source == 'find' {
        $result.stdout | split row (char nul)
    } else {
        $result.stdout | lines
    }
    $paths | where {|path| $path != '' and ($path | path type) == 'dir' } | uniq | to json --raw
}

def 'main resolve' [path: string]: nothing -> string {
    let cwd = ($path | path expand --strict)
    if ($cwd | path type) != 'dir' { error make {msg: $'Directory no longer exists: ($cwd)'} }
    let relative = if $cwd == $nu.home-dir { '~' } else {
        try { ['~' ($cwd | path relative-to $nu.home-dir)] | path join } catch { $cwd }
    }
    let label = if ($relative | str length) <= 128 {
        $relative
    } else {
        $'($cwd | path basename | str substring 0..<60)·($cwd | hash sha256)'
    }
    {cwd: $cwd, label: $label} | to json --raw
}

def main [] {}
