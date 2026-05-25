#!/usr/bin/env nu

def usage-left [providers: list, provider: string, limit: string]: nothing -> string {
    let usage = (
        do -i {
            $providers
            | where provider == $provider
            | first
            | get usage?
        }
    )

    let limit_usage = match $limit {
        'primary' => $usage.primary?
        'secondary' => $usage.secondary?
        'tertiary' => $usage.tertiary?
        _ => null
    }

    let used_percent = $limit_usage.usedPercent?

    if $used_percent == null {
        '--%'
    } else {
        let percent_left = (100 - ($used_percent | into int))
        $'($percent_left)%'
    }
}

let result = (^/opt/homebrew/bin/codexbar usage --format json --no-color | complete)

let providers = (do -i { $result.stdout | from json } | default [])

let codex_weekly_left = (usage-left $providers codex secondary)
let opencodego_monthly_left = (usage-left $providers opencodego tertiary)

^sketchybar --set $env.NAME label=$'($codex_weekly_left) ($opencodego_monthly_left)'
