#!/usr/bin/env nu
# Push notification CLI backed by ntfy (`~/.config/notify/config.toml` or NTFY_* env vars).

const DEFAULT_SERVER = 'https://ntfy.sh'

def config-dir []: nothing -> string {
    let base = ($env.XDG_CONFIG_HOME? | default { $nu.home-dir | path join '.config' })
    $base | path join 'notify'
}

def load-local-config []: nothing -> record {
    let dir = (config-dir)
    let toml_path = ($dir | path join 'config.toml')
    let json_path = ($dir | path join 'config.json')
    let topic_path = ($dir | path join 'topic')

    if ($toml_path | path exists) {
        let parsed = (open $toml_path)
        if ($parsed | describe | str starts-with 'record') { $parsed } else { {} }
    } else if ($json_path | path exists) {
        let parsed = (open $json_path)
        if ($parsed | describe | str starts-with 'record') { $parsed } else { {} }
    } else if ($topic_path | path exists) {
        { topic: (open --raw $topic_path | str trim) }
    } else {
        {}
    }
}

def normalize-priority [value: string]: nothing -> int {
    match ($value | str trim | str lowercase) {
        'min' | '1' => 1
        'low' | '2' => 2
        'default' | '3' => 3
        'high' | '4' => 4
        'urgent' | 'max' | '5' => 5
        _ => {
            error make { msg: $"Invalid priority '($value)'. Expected min, low, default, high, urgent \(or 1-5\)." }
        }
    }
}

def validate-http-url [value: string, label: string]: nothing -> string {
    let trimmed = ($value | str trim)
    if not ($trimmed =~ '^https?://') {
        error make { msg: $"Invalid ($label) URL '($trimmed)': must start with http:// or https://" }
    }
    $trimmed
}

def parse-tags [value?: string]: nothing -> list<string> {
    if $value == null {
        return []
    }
    $value
    | split row ','
    | each {|tag| $tag | str trim }
    | where {|tag| not ($tag | is-empty) }
}

def resolve-message [inline_msg?: string]: any -> string {
    let piped = $in

    if $inline_msg != null and not ($inline_msg | str trim | is-empty) {
        return ($inline_msg | str trim)
    }

    let stdin_text = if ($piped != null) and not ($piped | describe | str starts-with 'nothing') {
        $piped | into string
    } else if not (is-terminal --stdin) {
        open --raw /dev/stdin | into string
    } else {
        ''
    }

    let chosen = ($stdin_text | str trim)
    if ($chosen | is-empty) {
        error make { msg: 'Notification message is empty. Pass text as an argument or pipe it via stdin.' }
    }
    $chosen
}

def mask-topic [topic: string]: nothing -> string {
    let len = ($topic | str length)
    if $len <= 6 {
        '***'
    } else {
        $"($topic | str substring 0..3)***"
    }
}

# Send a push notification via ntfy using local config (~/.config/notify/config.toml) or NTFY_TOPIC.
def main [
    message?: string               # Notification body (or pipe via stdin)
    --title (-T): string           # Optional notification title
    --priority (-p): string = 'default' # Priority: min, low, default, high, urgent (or 1-5)
    --tags (-t): string            # Comma-separated tags or emoji shortcodes (e.g. warning,ci)
    --url (-u): string             # URL opened when tapping the notification
    --markdown (-m)                # Enable Markdown rendering in notification body
    --topic: string                # Override ntfy topic (prefer ~/.config/notify/config.toml or NTFY_TOPIC)
    --server: string               # Override ntfy server base URL (default: https://ntfy.sh)
    --dry-run (-n)                 # Print sanitized payload without sending HTTP request
]: any -> nothing {
    let piped = $in
    let cfg = (load-local-config)
    let resolved_message = ($piped | resolve-message $message)
    let resolved_priority = (normalize-priority $priority)
    let resolved_tags = (parse-tags $tags)

    let raw_server = (
        [$server, $env.NTFY_URL?, $cfg.url?, $DEFAULT_SERVER]
        | where {|item| $item != null and not (($item | into string | str trim) | is-empty) }
        | first
        | into string
    )
    let resolved_server = ((validate-http-url $raw_server 'server') | str trim --right --char '/')

    let raw_topic = (
        [$topic, $env.NTFY_TOPIC?, $cfg.topic?]
        | where {|item| $item != null and not (($item | into string | str trim) | is-empty) }
        | get -o 0
    )
    if $raw_topic == null {
        let cfg_file = ((config-dir) | path join 'config.toml')
        error make {
            msg: $"Missing ntfy topic. Set NTFY_TOPIC or create ($cfg_file) with: topic = \"jakmaz-<random>\""
        }
    }
    let resolved_topic = ($raw_topic | into string | str trim)
    let resolved_token = (
        [$env.NTFY_TOKEN?, $cfg.token?]
        | where {|item| $item != null and not (($item | into string | str trim) | is-empty) }
        | get -o 0
    )

    mut payload = {
        topic: $resolved_topic
        message: $resolved_message
        priority: $resolved_priority
    }

    if $title != null and not ($title | str trim | is-empty) {
        $payload = ($payload | insert title ($title | str trim))
    }
    if not ($resolved_tags | is-empty) {
        $payload = ($payload | insert tags $resolved_tags)
    }
    if $url != null and not ($url | str trim | is-empty) {
        $payload = ($payload | insert click (validate-http-url $url 'click'))
    }
    if $markdown {
        $payload = ($payload | insert markdown true)
    }

    if $dry_run {
        let sanitized = ($payload | update topic (mask-topic $resolved_topic))
        let preview = {
            server: $resolved_server
            authenticated: ($resolved_token != null)
            payload: $sanitized
        }
        print ($preview | to json)
        return
    }

    let headers = if $resolved_token != null {
        { Authorization: $"Bearer ($resolved_token | into string | str trim)" }
    } else {
        {}
    }

    let res = (
        http post
        --full
        --allow-errors
        --max-time 10sec
        --content-type 'application/json'
        --headers $headers
        $resolved_server
        ($payload | to json)
    )

    if $res.error? != null {
        error make { msg: $"ntfy request failed against ($resolved_server): ($res.error)" }
    }
    let status = ($res.status? | default 0)
    if $status < 200 or $status >= 300 {
        let body_msg = if $res.body? != null {
            $res.body | to json --raw
        } else {
            'empty response'
        }
        error make { msg: $"ntfy returned HTTP ($status) from ($resolved_server): ($body_msg)" }
    }
}
