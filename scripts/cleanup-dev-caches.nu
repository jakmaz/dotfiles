#!/usr/bin/env nu
# Selective macOS developer cleanup. Full package-cache purges are opt-in.

def available [command: string]: nothing -> bool {
    which $command | is-not-empty
}

def checked [command: string, ...args: string]: nothing -> string {
    let result = (run-external $command ...$args | complete)
    if $result.exit_code != 0 {
        error make {msg: $"($command) exited ($result.exit_code): ($result.stderr | str trim)"}
    }
    $result.stdout
}

def outcome [status: string, detail: string, bytes?: int]: nothing -> record {
    {status: $status, size: (if $bytes == null { null } else { $bytes | into filesize }), detail: $detail}
}

def step [target: string, action: closure]: nothing -> record {
    print $"\n($target)"
    try {
        do $action | merge {target: $target}
    } catch {|err|
        outcome failed $err.msg | merge {target: $target}
    }
}

def disk-size [paths: list<string>]: nothing -> int {
    if ($paths | is-empty) { return 0 }
    checked du '-sk' '--' ...$paths
    | lines
    | each { split row (char tab) | first | into int }
    | math sum
    | $in * 1024
}

def free-space []: nothing -> int {
    checked df '-Pk' /System/Volumes/Data
    | lines | last | split row -r '\s+' | get 3 | into int | $in * 1024
}

def inside [candidate: string, base: string]: nothing -> bool {
    try { $candidate | path expand | path relative-to $base | ignore; true } catch { false }
}

def activity []: nothing -> record {
    try {
        {
            ready: true
            commands: (checked ps '-axo' 'comm=' | lines)
            files: (checked lsof '-nP' '-F' 'n' | lines | where { str starts-with 'n/' } | each { str substring 1.. } | uniq)
            error: ''
        }
    } catch {|err|
        {ready: false, commands: [], files: [], error: $err.msg}
    }
}

# Check canonical containment; refuse symlink roots and open files. rm receives literal argv.
def clean-files [paths: list<string>, base: string, current: record, dry_run: bool]: nothing -> record {
    let existing = ($paths | where { path exists })
    if ($existing | is-empty) { return (outcome skipped 'Nothing to remove') }
    if not $current.ready { error make {msg: $"Cannot check active files: ($current.error)"} }
    let root = ($base | path expand --strict)
    if $root in ['/' $nu.home-dir] or (($base | path type) == symlink) {
        error make {msg: $"Refusing unsafe cleanup root: ($base)"}
    }
    let safe = ($existing | each {|path|
        let resolved = ($path | path expand --strict)
        if (($path | path type) == symlink) or not (inside $resolved $root) {
            error make {msg: $"Refusing path outside cleanup root: ($path)"}
        }
        if ($current.files | any {|file| inside $file $resolved }) {
            print $"  Skipping open path: ($path)"
            null
        } else { $resolved }
    } | compact)
    if ($safe | is-empty) { return (outcome skipped 'All candidates are in use') }
    let bytes = (disk-size $safe)
    print ($safe | each {|path| {path: $path, size: ((disk-size [$path]) | into filesize)} })
    if $dry_run { return (outcome planned 'Would remove listed paths' $bytes) }
    checked rm '-r' '--' ...$safe | ignore
    outcome done 'Removed listed paths' $bytes
}

def old-paths [paths: list<string>, cutoff: datetime]: nothing -> list<string> {
    if ($paths | is-empty) { return [] }
    ls -D ...$paths | where modified < $cutoff | get name
}

def staged-installers [current: record, cutoff: datetime, dry_run: bool]: nothing -> record {
    if not (available brew) { return (outcome skipped 'Homebrew not installed') }
    if ($current.commands | any { $in =~ '(?i)(^|/)(brew|ruby|installer|softwareupdate)$' }) {
        return (outcome skipped 'Homebrew or an installer is running')
    }
    let prefix = (checked brew '--prefix' | str trim)
    let temporary = ($env.HOMEBREW_TEMP? | default ($prefix | path join var homebrew tmp))
    let base = ($temporary | path join '.caskroom')
    if not ($base | path exists) { return (outcome skipped 'No installation staging') }
    let candidates = (old-paths (glob ($base | path join '*' '*') --no-file --no-symlink) $cutoff)
    if ($candidates | is-empty) { return (outcome skipped 'No old installation copies') }

    # Failed installations can leave links behind. Preserve any copy still referenced by an installed artifact.
    let roots = ([$prefix /Applications ($nu.home-dir | path join Applications)
        ($nu.home-dir | path join Library Fonts) /Library/Fonts /Library/Java/JavaVirtualMachines
        /usr/local/bin] | where { path exists })
    let references = (checked find ...$roots '-path' $base '-prune' '-o' '-type' l '-print0'
        | split row (char nul) | where { is-not-empty }
        | each {|link| try { $link | path expand --strict } catch { null } } | compact)
    let unreferenced = ($candidates | where {|path|
        let resolved = ($path | path expand --strict)
        not ($references | any {|reference| inside $reference $resolved })
    })
    clean-files $unreferenced $base $current $dry_run
}

def docker-cache [dry_run: bool]: nothing -> record {
    if not (available docker) { return (outcome skipped 'Docker not installed') }
    let socket = ($nu.home-dir | path join .docker run docker.sock)
    if not ($socket | path exists) { return (outcome skipped 'Local Docker Desktop socket unavailable') }
    # Explicit local endpoint; ignore environment/context overrides that could select a remote daemon.
    with-env {DOCKER_CONTEXT: null, DOCKER_HOST: null, DOCKER_TLS_VERIFY: null, DOCKER_CERT_PATH: null} {
        let endpoint = $"unix://($socket)"
        let info = (^docker --host $endpoint info | complete)
        if $info.exit_code != 0 { return (outcome skipped 'Local Docker Desktop unavailable') }
        if $dry_run {
            return (outcome planned 'Local build cache only: unused for 7 days; keep 2 GB')
        }
        checked docker '--host' $endpoint builder prune '--force' '--filter' until=168h '--keep-storage' 2GB | print
        outcome done 'Pruned local build cache only'
    }
}

# Report only: project artifacts require a separate decision about which projects are inactive.
def project-report [] {
    let root = ($nu.home-dir | path join git)
    if not ($root | path exists) { print 'No ~/git directory'; return }
    let paths = (checked find $root '-type' d '(' '-name' node_modules '-o' '-name' target '-o' '-name' .next '-o' '-name' dist ')' '-prune' '-print0'
        | split row (char nul) | where { is-not-empty })
    print ($paths | each {|path| {path: $path, size: ((disk-size [$path]) | into filesize)} } | sort-by size --reverse)
    print 'Report only. Review inactive projects before removing any of these folders.'
}

# Run monthly or when storage is tight. --days controls installer/log retention.
def main [
    --dry-run          # Show actions and sizes without changing files or caches.
    --aggressive       # Also purge Homebrew, Bun, npm and pip download caches.
    --days: int = 14    # Minimum age in days for staged installers and diagnostic logs.
    --projects         # Report project dependencies/build folders only; perform no cleanup.
] {
    if $days < 1 { error make {msg: '--days must be at least 1'} }
    if $projects { project-report; return }
    let before = (free-space)
    let cutoff = ((date now) - ($days * 1day))
    let current = (activity)
    print $"Free before: ($before | into filesize | format filesize GB)"
    if $dry_run { print 'DRY RUN: no cleanup commands or deletions will run.' }
    mut results = []

    $results = ($results | append (step Homebrew {
        if not (available brew) { return (outcome skipped 'Homebrew not installed') }
        let cache = (checked brew '--cache' | str trim)
        let size = (if ($cache | path exists) { disk-size [$cache] } else { 0 })
        with-env {HOMEBREW_NO_AUTOREMOVE: '1'} {
            if $dry_run {
                checked brew cleanup '--dry-run' | print
                outcome planned 'brew cleanup; preserve installed download cache' $size
            } else {
                checked brew cleanup | print
                outcome done 'brew cleanup; preserve installed download cache' $size
            }
        }
    }))
    $results = ($results | append (step 'Staged installers' { staged-installers $current $cutoff $dry_run }))
    $results = ($results | append (step 'Arduino archives' {
        if ($current.commands | any { $in =~ '(?i)arduino' }) {
            return (outcome skipped 'Arduino is running')
        }
        let base = ($nu.home-dir | path join Library Arduino15 staging)
        clean-files [$base] $base $current $dry_run
    }))
    $results = ($results | append (step uv {
        if not (available uv) { return (outcome skipped 'uv not installed') }
        let cache = (checked uv cache dir | str trim)
        let size = (if ($cache | path exists) { disk-size [$cache] } else { 0 })
        if $dry_run { outcome planned 'uv cache prune; eligible portion determined by uv' $size } else {
            checked uv cache prune | print
            outcome done 'uv cache prune' $size
        }
    }))
    $results = ($results | append (step 'Docker build cache' { docker-cache $dry_run }))
    $results = ($results | append (step 'Old T3 diagnostic logs' {
        let base = ($nu.home-dir | path join .t3 userdata logs)
        if not ($base | path exists) { return (outcome skipped 'No T3 logs') }
        let traces = (glob ($base | path join '*.trace.ndjson.*') --no-dir --no-symlink
            | where { $in =~ '\.trace\.ndjson\.\d+$' })
        let provider = (glob ($base | path join provider 'events.*.log*') --no-dir --no-symlink)
        let paths = (old-paths ($traces | append $provider) $cutoff)
        clean-files $paths $base $current $dry_run
    }))

    if $aggressive {
        $results = ($results | append (step 'Full Homebrew cache' {
            if ($current.commands | any { $in =~ '(?i)(^|/)(brew|ruby|installer|softwareupdate)$' }) {
                return (outcome skipped 'Homebrew or an installer is running')
            }
            let base = (if (available brew) { checked brew '--cache' | str trim } else { $nu.home-dir | path join Library Caches Homebrew })
            clean-files [$base] $base $current $dry_run
        }))
        $results = ($results | append (step 'Full Bun cache' {
            if ($current.commands | any { $in =~ '(?i)(bun|node|npm|npx)' }) {
                return (outcome skipped 'Bun or Node is running')
            }
            let bun_cache = ($env.BUN_INSTALL_CACHE_DIR? | default ($nu.home-dir | path join .bun install cache))
            clean-files [$bun_cache] $bun_cache $current $dry_run
        }))
        $results = ($results | append (step 'Full npm cache' {
            if ($current.commands | any { $in =~ '(?i)(bun|node|npm|npx)' }) {
                return (outcome skipped 'Bun or Node is running')
            }
            let npm_cache = ($nu.home-dir | path join .npm _cacache)
            clean-files [$npm_cache] $npm_cache $current $dry_run
        }))
        $results = ($results | append (step 'Full pip cache' {
            if ($current.commands | any { $in =~ '(?i)(pip|python)' }) {
                return (outcome skipped 'Python or pip is running')
            }
            let pip = (if (available pip3) { 'pip3' } else if (available pip) { 'pip' } else { null })
            if $pip == null { return (outcome skipped 'pip not installed') }
            let cache = (checked $pip cache dir | str trim)
            if not ($cache | path exists) { return (outcome skipped 'No pip cache') }
            let size = (if ($cache | path exists) { disk-size [$cache] } else { 0 })
            if $dry_run { outcome planned $"($pip) cache purge" $size } else {
                checked $pip cache purge | print
                outcome done $"($pip) cache purge" $size
            }
        }))
    }

    print ($results | select target status size detail)
    print 'Size is the inspected cache/candidate size, not guaranteed reclaimed space.'
    let after = (free-space)
    print $"Free now: ($after | into filesize | format filesize GB)"
    if not $dry_run {
        let delta = ($after - $before)
        print $"Measured free-space change: ($delta) bytes. Background activity can affect this number."
    }
    if ($results | any { $in.status == failed }) {
        print -e 'Cleanup finished with failures. See failed steps above.'
        exit 1
    }
    print (if $dry_run { 'Dry run complete.' } else { 'Cleanup complete.' })
}
