#!/usr/bin/env nu
# Markdown / clipboard -> personal monochrome PDF generator via pandoc + typst.

const SCRIPT_SELF = path self

def default-template-path []: nothing -> string {
    $SCRIPT_SELF
    | path expand --strict
    | path dirname
    | path dirname
    | path join 'pandoc' 'templates' 'jakmaz.typ'
}

def ensure-homebrew-path []: nothing -> nothing {
    let brew_bin = '/opt/homebrew/bin'
    if not ($brew_bin in $env.PATH) {
        $env.PATH = ($env.PATH | prepend $brew_bin)
    }
}

def slugify [value: string]: nothing -> string {
    let ascii = (
        [
            ['ą' 'a'] ['ć' 'c'] ['ę' 'e'] ['ł' 'l'] ['ń' 'n']
            ['ó' 'o'] ['ś' 's'] ['ź' 'z'] ['ż' 'z']
        ]
        | reduce --fold ($value | str lowercase) {|pair, acc|
            $acc | str replace --all $pair.0 $pair.1
        }
    )
    $ascii
    | str replace --all --regex '[^a-z0-9]+' '-'
    | str trim --char '-'
}

def default-downloads-path [title?: string]: nothing -> string {
    let downloads = ($nu.home-dir | path join 'Downloads')
    mkdir $downloads
    let stamp = (date now | format date '%Y%m%d-%H%M%S')
    let base = if $title != null {
        let slug = (slugify $title)
        if ($slug | is-empty) { $"note-($stamp)" } else { $slug }
    } else {
        $"note-($stamp)"
    }
    let candidate = ($downloads | path join $"($base).pdf")
    if ($candidate | path exists) {
        $downloads | path join $"($base)-(date now | format date '%H%M%S').pdf"
    } else {
        $candidate
    }
}

def checked-run [command: string, args: list<string>, stdin_text?: string]: nothing -> string {
    let res = if $stdin_text != null {
        $stdin_text | run-external $command ...$args | complete
    } else {
        run-external $command ...$args | complete
    }
    if $res.exit_code != 0 {
        let detail = ($res.stderr | str trim)
        error make {msg: $"($command) failed \(exit ($res.exit_code)\): ($detail)"}
    }
    $res.stdout
}

def copy-file-to-clipboard [pdf_path: string]: nothing -> nothing {
    let abs_path = ($pdf_path | path expand --strict)
    checked-run 'osascript' [
        '-e' 'on run argv'
        '-e' 'set the clipboard to (POSIX file (item 1 of argv))'
        '-e' 'end run'
        $abs_path
    ] | ignore
}

# Render a Markdown file, piped text, or macOS clipboard to a styled PDF.
def main [
    input?: path              # Input .md/.txt file (defaults to stdin pipe or clipboard)
    --title (-T): string      # Document header title (also used for filename slug)
    --subtitle (-s): string   # Document header subtitle
    --date (-d): string       # Document header date ("today" -> YYYY-MM-DD)
    --lang (-l): string       # Document language code (e.g. "en", "pl")
    --out (-o): path          # Output PDF path
    --plain (-p)              # Disable footer logo branding
    --editorial (-e)          # Use Geist Serif display headings (Title, H1, H2)
    --raw                     # Treat input as plain text (preserve line breaks, ignore $math$)
    --clip (-c)               # Force reading from macOS clipboard (pbpaste)
    --reveal (-r)             # Reveal generated PDF in Finder
    --open (-O)               # Open generated PDF in Preview
    --no-copy (-n)            # Do not copy generated PDF file to clipboard
    --template: string = ''   # Pandoc Typst template name or path (defaults to dotfiles/pandoc/templates/jakmaz.typ)
]: nothing -> nothing {
    ensure-homebrew-path

    let resolved_template = if ($template | str trim | is-empty) {
        default-template-path
    } else {
        $template
    }

    let from_fmt = if $raw {
        'gfm-yaml_metadata_block+hard_line_breaks-tex_math_dollars'
    } else {
        'gfm-yaml_metadata_block'
    }

    let resolved_date = if $date == 'today' {
        date now | format date '%Y-%m-%d'
    } else {
        $date
    }

    mut pandoc_args = [
        '-f' $from_fmt
        $"--template=($resolved_template)"
        '--pdf-engine=typst'
        '-V' $"brand=(not $plain)"
    ]

    if $title != null and not ($title | str trim | is-empty) {
        $pandoc_args = ($pandoc_args | append ['-M' $"title=($title)"])
    }
    if $subtitle != null and not ($subtitle | str trim | is-empty) {
        $pandoc_args = ($pandoc_args | append ['-M' $"subtitle=($subtitle)"])
    }
    if $resolved_date != null and not ($resolved_date | str trim | is-empty) {
        $pandoc_args = ($pandoc_args | append ['-M' $"date=($resolved_date)"])
    }
    if $lang != null and not ($lang | str trim | is-empty) {
        $pandoc_args = ($pandoc_args | append ['-V' $"lang=($lang)"])
    }
    if $editorial {
        $pandoc_args = ($pandoc_args | append ['-V' 'editorial=true'])
    }

    let out_path = if $input != null {
        let abs_in = ($input | path expand)
        if not ($abs_in | path exists) {
            error make {msg: $"File not found: ($input)"}
        }
        let target = if $out != null {
            $out | path expand
        } else {
            let parsed = ($abs_in | path parse)
            $parsed.parent | path join $"($parsed.stem).pdf"
        }
        mkdir ($target | path dirname)
        checked-run 'pandoc' ([$abs_in] | append $pandoc_args | append ['-o' $target]) | ignore
        $target
    } else {
        let piped = if $clip or (is-terminal --stdin) {
            ''
        } else {
            open --raw /dev/stdin | into string
        }

        let content = if not $clip and not ($piped | str trim | is-empty) {
            $piped
        } else {
            checked-run 'pbpaste' []
        }

        if ($content | str trim | is-empty) {
            error make {msg: 'Clipboard and stdin are empty.'}
        }

        let target = if $out != null {
            $out | path expand
        } else {
            default-downloads-path $title
        }
        mkdir ($target | path dirname)
        checked-run 'pandoc' ($pandoc_args | append ['-o' $target]) $content | ignore
        $target
    }

    if not $no_copy {
        copy-file-to-clipboard $out_path
    }
    if $reveal {
        checked-run 'open' ['-R' $out_path] | ignore
    }
    if $open {
        checked-run 'open' [$out_path] | ignore
    }

    print $out_path
}
