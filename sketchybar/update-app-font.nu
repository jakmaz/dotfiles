#!/usr/bin/env nu

def download-asset [release: record, name: string]: nothing -> binary {
    let matches = ($release.assets | where name == $name)
    if ($matches | length) != 1 {
        error make {msg: $'Expected one ($name) asset in ($release.tag_name)'}
    }
    let asset = ($matches | first)
    let digest = ($asset.digest? | default '')
    if $digest !~ '^sha256:[0-9a-f]{64}$' {
        error make {msg: $'Missing or invalid SHA-256 digest for ($name)'}
    }

    # Bypass cached GitHub redirects whose signed download URLs have expired.
    let url = $'($asset.browser_download_url)?update=(random uuid)'
    let bytes = (http get --raw --max-time 30sec $url | into binary)
    if $digest != $'sha256:($bytes | hash sha256)' {
        error make {msg: $'SHA-256 mismatch for ($name)'}
    }
    $bytes
}

def with-stage [parent: path, action: closure]: nothing -> nothing {
    # Stage beside the destination so each replacement is an atomic rename.
    let stage = (mktemp -d -p $parent '.app-font-update.XXXXXXXX')
    let failure = (try { do $action $stage; null } catch {|err| $err })
    if $failure.code? != 'app-font-rollback-failed' {
        rm --permanent --recursive $stage
    }
    if $failure != null { error make $failure }
}

def install-assets [font: binary, map: binary, font_dir: path, plugin_dir: path]: nothing -> nothing {
    let font_path = ($font_dir | path join 'sketchybar-app-font.ttf')
    let map_path = ($plugin_dir | path join 'icon_map.sh')
    if ($font_path | path type) not-in [file null] or ($map_path | path type) != 'file' {
        error make {msg: 'Expected regular files for the app font and the existing icon map'}
    }

    with-stage $font_dir {|font_stage|
        with-stage $plugin_dir {|map_stage|
            let new_font = ($font_stage | path join 'new-font')
            let new_map = ($map_stage | path join 'new-map')
            let old_map = ($map_stage | path join 'icon_map.sh')
            $font | save --raw $new_font
            $map | save --raw $new_map
            ^/bin/chmod 644 $new_font
            ^/bin/chmod 755 $new_map
            cp --preserve [mode] $map_path $old_map

            mv --force $new_map $map_path
            try {
                mv --force $new_font $font_path
            } catch {|install_error|
                try {
                    mv --force $old_map $map_path
                } catch {|rollback_error|
                    error make {
                        code: 'app-font-rollback-failed'
                        msg: $'Font installation and icon map restoration failed. The previous map is at ($old_map).'
                        inner: [$install_error $rollback_error]
                    }
                }
                error make $install_error
            }
        }
    }
}

# Update the SketchyBar app font and its matching icon map from GitHub.
def main []: nothing -> nothing {
    let font_dir = ($nu.home-dir | path join Library Fonts)
    let plugin_dir = ($env.FILE_PWD | path join plugins)
    if $env.SKETCHYBAR_APP_FONT_UPDATE_LOCKED? != '1' {
        mkdir $font_dir
        let lock = ($font_dir | path join '.sketchybar-app-font-update.lock')
        with-env {SKETCHYBAR_APP_FONT_UPDATE_LOCKED: '1'} {
            ^/usr/bin/lockf -t 0 $lock $nu.current-exe --no-config-file $env.CURRENT_FILE
        }
        return
    }

    let release = (http get --max-time 20sec https://api.github.com/repos/kvndrsslr/sketchybar-app-font/releases/latest)
    let font = (download-asset $release 'sketchybar-app-font.ttf')
    let map = (download-asset $release 'icon_map.sh')
    install-assets $font $map $font_dir $plugin_dir
    print $'Installed sketchybar-app-font ($release.tag_name).'
    ^sketchybar --reload
}
