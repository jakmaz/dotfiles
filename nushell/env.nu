# Nushell Environment Config File
#
# version = "0.113.0"

$env.PATH = (
    $env.PATH
    | append '/opt/homebrew/bin'
    | append '/opt/homebrew/sbin'
    | append '/usr/local/bin'
    | append '/Users/jakubmazur/.bun/bin'
    | append ($nu.home-dir | path join '.cargo' 'bin')
    | append ($nu.home-dir | path join '.elan' 'bin')
    | append '/Users/jakubmazur/go/bin'
    | append '/Users/jakubmazur/.local/bin'
    | append ($env.HOME | path join 'Applications/Coq-Platform~8.20~2025.01.app/Contents/Resources/bin')
    | uniq
)

$env.COQLIB = ($env.HOME | path join 'Applications/Coq-Platform~8.20~2025.01.app/Contents/Resources/lib/coq')

$env.EDITOR = "nvim"
$env.VISUAL = "nvim"

const NU_LIB_DIRS = [
    ($nu.default-config-dir | path join 'scripts')
    ($nu.data-dir | path join 'completions')
]

const NU_PLUGIN_DIRS = [
    ($nu.default-config-dir | path join 'plugins')
]

let zoxide_init = ('~/.zoxide.nu' | path expand)
if not ($zoxide_init | path exists) {
    zoxide init nushell | save -f $zoxide_init
}

$env.CARAPACE_BRIDGES = 'zsh,fish,bash,inshellisense'

let carapace_cache = ('~/.cache/carapace' | path expand)
let carapace_init = ($carapace_cache | path join 'init.nu')
if not ($carapace_init | path exists) {
    mkdir $carapace_cache
    carapace _carapace nushell | save --force $carapace_init
}
