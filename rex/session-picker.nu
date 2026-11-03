#!/usr/bin/env nu

# Rex's clean shell environment does not include Homebrew on PATH.
$env.PATH = ($env.PATH | append '/opt/homebrew/bin' | uniq)

def --wrapped rex-json [...args: string] {
    let result = (^rex --autostart=false ...$args | complete)
    if $result.exit_code != 0 {
        error make {msg: ($result.stderr | str trim)}
    }
    $result.stdout | from json
}

def directory-entries [mode: string]: nothing -> list<record> {
    let result = if $mode == 'find' {
        ^fd --hidden --max-depth 2 --type d --exclude .Trash . $nu.home-dir | complete
    } else {
        ^zoxide query --list | complete
    }
    $result.stdout | lines | where {|path| ($path | path type) == 'dir' } | each {|path|
        {kind: directory, value: ($path | path expand --strict), label: $path}
    }
}

def list-entries [mode: string]: nothing -> string {
    let entries = if $mode in ['all' 'sessions' 'pins'] {
        (rex-json do picker_entries --json).entries
        | where {|entry| $mode == 'all' or $entry.kind == (if $mode == 'sessions' { 'session' } else { 'pin' }) }
    } else { [] }
    let directories = if $mode in ['all' 'zoxide' 'find'] { directory-entries $mode } else { [] }
    $entries | append $directories | uniq | each {|entry|
        let display = ($entry.label | str replace --all --regex '[\x00-\x1f\x7f]' ' ')
        $"($entry | to json --raw)\t[($entry.kind)] ($display)"
    } | str join "\n"
}

def shell-quote [value: string]: nothing -> string {
    "'" + ($value | str replace --all "'" "'\\''") + "'"
}

def resolve-entry [entry: record]: nothing -> record {
    if $entry.kind == 'session' {
        return $entry
    }
    let cwd = ($entry.value | path expand --strict)
    if ($cwd | path type) != 'dir' { error make {msg: $'Directory no longer exists: ($cwd)'} }
    let relative = if $cwd == $nu.home-dir { '~' } else {
        try { ['~' ($cwd | path relative-to $nu.home-dir)] | path join } catch { $cwd }
    }
    let label = if $entry.kind == 'pin' { $entry.label } else if ($relative | str length) <= 128 {
        $relative
    } else {
        $'($cwd | path basename | str substring 0..<60)·($cwd | hash sha256)'
    }
    {kind: project, cwd: $cwd, label: $label}
}

def connect [entry: record, client: string] {
    let target = (resolve-entry $entry)
    if $target.kind == 'session' {
        rex-json --client $client do session.select $'session_id=($target.value)' | ignore
    } else {
        let args = ($target | reject kind | to json --raw)
        rex-json --client $client do open_project --args $args | ignore
    }
}

def 'main list' [mode: string = 'all'] {
    print (list-entries $mode)
}

def main [client: string] {
    let reload = $'(shell-quote /opt/homebrew/bin/nu) --no-config-file (shell-quote $env.CURRENT_FILE) list'
    let bindings = [
        ['ctrl-a' 'all'] ['ctrl-t' 'sessions'] ['ctrl-g' 'pins'] ['ctrl-x' 'zoxide'] ['ctrl-f' 'find']
    ] | each {|binding|
        ['--bind' ($binding.0 + ':change-prompt(' + $binding.1 + '> )+reload:' + $reload + ' ' + $binding.1)]
    } | flatten
    try {
        let selection = (list-entries all | ^fzf
            --no-sort --no-multi --layout=reverse --border
            --delimiter "\t" --with-nth '2..' --prompt 'all> '
            --header '  ^a all  ^t sessions  ^g pins  ^x zoxide  ^f find'
            --with-shell '/bin/sh -c' ...$bindings | complete)
        if $selection.exit_code in [1 130] { return }
        if $selection.exit_code != 0 { error make {msg: ($selection.stderr | str trim)} }
        let selected = ($selection.stdout | str trim)
        if $selected == '' { return }
        connect ($selected | split row "\t" | first | from json) $client
    } catch {|err|
        print --stderr ($err.rendered? | default $err.msg)
        input 'Press Enter to close…' | ignore
    }
}
