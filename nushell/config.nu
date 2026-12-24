# Nushell Config File
#
# version = "0.113.0"

$env.config.show_banner = false
$env.config.edit_mode = "vi"
$env.config.buffer_editor = "nvim"

$env.config.cursor_shape.vi_insert = "line"
$env.config.cursor_shape.vi_normal = "block"

$env.config.hooks.display_output = "if (term size).columns >= 100 { table -e --icons } else { table }"

$env.config.abbreviations = {
    # just
    jr: "just run"
    jb: "just build"
    jd: "just dev"
    jt: "just test"
    js: "just start"
    jl: "just --list"
    jc: "just clean"

    # bun
    bd: "bun run dev"
    bb: "bun run build"
    bs: "bun run start"
    bo: "bun outdated"
    ba: "bun add"
    bt: "bun run test"
    bl: "bun run lint"
    bf: "bun run format"
    bp: "bun run preview"
    bv: "bun --version"
    bnew: "bun create next-app"

    # shadcn
    bsi: "bunx --bun shadcn@latest init"
    bsa: "bunx --bun shadcn@latest add"

    # npm
    nd: "npm run dev"
    nb: "npm run build"
    ns: "npm run start"
    no: "npm outdated"
    na: "npm install"
    nt: "npm run test"
    nl: "npm run lint"
    nf: "npm run format"
    np: "npm run preview"
    nv: "npm --version"
    nnew: "npx create-next-app"
    nsi: "npx shadcn@latest init"
    nsa: "npx shadcn@latest add"

    # go
    gb: "go build"
    gr: "go run"
    gt: "go test"
    gta: "go test ./..."
    gm: "go mod"
    gmt: "go mod tidy"
    gmv: "go mod verify"
    gmi: "go mod init"
    gf: "go fmt"
    gc: "go clean"
    gv: "go version"
    gi: "go install"
    gg: "go get"
    ggu: "go get -u"
    gwork: "go work"
    gvet: "go vet"
    gdoc: "go doc"
    ggen: "go generate"
    glist: "go list"
    genv: "go env"

    # docker
    d: "docker"
    dc: "docker compose"
    dps: "docker ps"
    di: "docker images"
    dex: "docker exec -it"
    dlog: "docker logs"
    dstop: "docker stop"
    drm: "docker rm"
    drmi: "docker rmi"
    dprune: "docker system prune"

    # system/navigation
    ll: "ls -la"
    "..": "cd .."
    "...": "cd ../.."
    "....": "cd ../../.."

    # tools
    v: "nvim"
    oc: "opencode"
    lg: "lazygit"
    ld: "lazydocker"
}

# Starship
$env.STARSHIP_SHELL = "nu"

def create-left-prompt [] {
    starship prompt --cmd-duration $env.CMD_DURATION_MS $'--status=($env.LAST_EXIT_CODE)'
}

$env.PROMPT_COMMAND = {|| create-left-prompt }
$env.PROMPT_COMMAND_RIGHT = ""
$env.PROMPT_INDICATOR_VI_INSERT = ""
$env.PROMPT_INDICATOR_VI_NORMAL = ""
$env.PROMPT_MULTILINE_INDICATOR = ": "

# Integrations
source ~/.zoxide.nu
source ~/.cache/carapace/init.nu
# Carapace still generates the pre-0.116 completer signature.
if (version | get version | into semver) >= ('0.116.0' | into semver) {
    $env.config.completions.external.completer = {|place|
        carapace ($place.command | first) nushell ...$place.command | from json
    }
}
source ~/.local/share/atuin/init.nu

# Behavior overrides — keep as aliases so history stays short.
alias cp = cp -r
alias vim = nvim
alias cd = z
alias press = press.nu
alias notify = notify.nu

# Custom commands with args or specific behavior.
alias myip = curl ifconfig.me
alias ports = netstat -tulpn
def path [] { $env.PATH }
alias moviessync = rsync -av --progress --ignore-existing `/Volumes/Jakub's SSD/Movies/` /Volumes/main-pool/Upload/Movies/
def tunnel [port: any = 3000] {
    cloudflared --url $"http://localhost:($port)"
}

def brewup [] {
    brew update
    brew upgrade
    brew cleanup
    brew vulns --severity=high
}

def skillsup [] {
    let lock_link = ($nu.home-dir | path join '.agents' '.skill-lock.json')
    let dotfiles = if ($lock_link | path type) == 'symlink' {
        $lock_link | path expand | path dirname | path dirname
    } else {
        $nu.home-dir | path join 'git' 'dotfiles'
    }

    let lock_rel = 'agents/.skill-lock.json'
    let pre_dirty = (git -C $dotfiles status --porcelain -- $lock_rel | str trim | is-not-empty)

    do {
        hide-env -i XDG_STATE_HOME
        ^bunx skills update -g
    }

    let post_dirty = (git -C $dotfiles status --porcelain -- $lock_rel | str trim | is-not-empty)
    if $post_dirty and not $pre_dirty {
        git -C $dotfiles commit --only -m 'chore(skills): update lockfile' -- $lock_rel
    } else if $pre_dirty {
        print '⚠️  Skipped auto-commit: agents/.skill-lock.json already had uncommitted changes.'
    }
}

def --env y [...args] {
    let tmp = (mktemp -t "yazi-cwd.XXXXXX")
    yazi ...$args --cwd-file $tmp
    let cwd = (open $tmp)
    if $cwd != "" and $cwd != $env.PWD {
        cd $cwd
    }
    rm -fp $tmp
}


def --env mkcd [dir: string] {
    mkdir $dir
    cd $dir
}
