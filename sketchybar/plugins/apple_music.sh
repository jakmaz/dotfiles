#!/usr/bin/env sh

# Handle hover events
if [ "$SENDER" = "mouse.entered" ]; then
    # Mouse entered: Animate bottom border (underline) appearance
    sketchybar --animate tanh 15 \
        --set "$NAME" \
            background.border_width=2 \
            background.border_color=0xffffffff \
            background.border_position=bottom
    exit 0
elif [ "$SENDER" = "mouse.exited" ]; then
    # Mouse exited: Animate bottom border away
    sketchybar --animate tanh 15 \
        --set "$NAME" \
            background.border_width=0 \
            background.border_color=0x00000000
    exit 0
fi

# Handle click events
if [ "$SENDER" = "mouse.clicked" ]; then
    case "$BUTTON" in
        "left")
            # Left click: Open Music app
            open -a "Music"
            ;;
        "right")
            # Right click: Play/Pause toggle
            osascript -e '
            tell application "Music"
                if it is running then
                    if player state is playing then
                        pause
                    else
                        play
                    end if
                else
                    -- If Music app is not running, start it and play
                    activate
                    play
                end if
            end tell
            '
            ;;
    esac
    exit 0
fi

# Only the center item handles playback and layout updates for both items.
[ "$NAME" = apple_music ] || exit 0

MUSIC_RUNTIME_DIR=${TMPDIR:-$HOME/Library/Caches}
PLAYBACK_NOTICE_FILE="$MUSIC_RUNTIME_DIR/sketchybar-apple-music.notice"

# Serialize playback and layout events so a late layout update can't restore a paused track.
if [ "${1:-}" != render ]; then
    # Let an in-progress handoff see new playback events before they acquire the lock.
    if [ "$SENDER" = apple_music_change ]; then
        printf '%s\n' "$$" > "$PLAYBACK_NOTICE_FILE" || exit 1
    fi
    exec lockf -k -t 5 "$MUSIC_RUNTIME_DIR/sketchybar-apple-music.lock" "$0" render
fi

MUSIC_ITEMS='/^apple_music/'
# Read the serialized title as text because it can contain unescaped quotes.
ITEM_STATE=$(sketchybar --query apple_music | awk -F '"' '
    $2 == "drawing" && !drawing { drawing = $4 }
    $2 == "icon" { icon = 1 }
    icon && $2 == "color" { printf "%s %s ", drawing, $4; icon = 0 }
    $2 == "label" {
        getline
        sub(/^[[:blank:]]*"value": "/, "")
        title = $0
        while (getline > 0 && $0 !~ /^\t\t"drawing": "(on|off)",$/) {
            title = title "\n" $0
        }
        sub(/",$/, "", title)
        print title
        exit
    }
')
DRAWING=${ITEM_STATE%% *}
ITEM_STATE=${ITEM_STATE#* }
ICON_COLOR=${ITEM_STATE%% *}
DISPLAYED_TRACK=${ITEM_STATE#* }

case "$SENDER" in
    display_change|front_app_updated|front_app_will_resize|apple_music_fade_finished)
        # Playback events also refresh the layout when Music starts.
        [ "$DRAWING" = on ] || exit 0
        ;;
esac

current_track() {
    osascript -e '
      tell application "Music"
        if it is running and player state is playing then
          set trackName to name of current track
          set artistName to artist of current track
          return trackName & " – " & artistName
        else
          return ""
        end if
      end tell
    '
}

latest_playback_notice() {
    if [ -f "$PLAYBACK_NOTICE_FILE" ]; then
        cat "$PLAYBACK_NOTICE_FILE"
    fi
}

PLAYBACK_NOTICE=$(latest_playback_notice)
if [ "$SENDER" = front_app_will_resize ]; then
    TRACK=$DISPLAYED_TRACK
    [ -n "$TRACK" ] || exit 0
else
    TRACK=$(current_track)
fi

if [ -z "$TRACK" ]; then
    [ "$DRAWING" = on ] || exit 0
    if [ "$ICON_COLOR" = 0xffffff ]; then
        sketchybar --set "$MUSIC_ITEMS" drawing=off label="" \
            icon.color=0x00ffffff label.color=0x00ffffff icon.y_offset=0 label.y_offset=0 \
            background.border_width=0 background.border_color=0x00000000
        exit 0
    fi

    if [ "$SENDER" != apple_music_fade_finished ]; then
        sketchybar --animate sin 13 --set "$MUSIC_ITEMS" \
            icon.color=0x00ffffff label.color=0x00ffffff background.border_color=0x00000000 || exit 1
    fi

    # Leave the render lock free during the fade so playback can reverse it.
    (sleep 0.25 && sketchybar --trigger apple_music_fade_finished) </dev/null >/dev/null 2>&1 &
    exit 0
fi

[ "$SENDER" != apple_music_fade_finished ] || exit 0

# Other playback events can render while the app pill is still growing.
APP_TARGET_FILE="$MUSIC_RUNTIME_DIR/sketchybar-front-app.target"
NEXT_APP_LABEL=
NEXT_APP_ICON=
if [ -r "$APP_TARGET_FILE" ]; then
    {
        IFS= read -r NEXT_APP_LABEL
        IFS= read -r NEXT_APP_ICON
    } < "$APP_TARGET_FILE"
fi

LAYOUT=$(
    DISPLAYS=$(sketchybar --query displays) || exit 1
    FRONT_APP=$(sketchybar --query front_app) || exit 1
    osascript -l JavaScript - "$DISPLAYS" "$FRONT_APP" "$TRACK" "$NEXT_APP_LABEL" "$NEXT_APP_ICON" <<'JXA'
ObjC.import('AppKit');
ObjC.import('CoreText');

function run([displaysJson, frontAppJson, track, nextLabel, nextIcon]) {
    const displays = JSON.parse(displaysJson);
    const frontApp = JSON.parse(frontAppJson);
    const screens = $.NSScreen.screens;
    // Both app and music labels use the default bar font.
    const measureLabel = renderedWidth(frontApp.label);
    const nextWidth = nextLabel
        ? measureLabel(nextLabel) + renderedWidth(frontApp.icon)(nextIcon)
        : 0;
    const external = [];
    let laptop = 0;
    let laptopLabel = '';

    for (let i = 0; i < screens.count; i++) {
        const screen = screens.objectAtIndex(i);
        const id = ObjC.unwrap(screen.deviceDescription.objectForKey('NSScreenNumber'));
        const display = displays.find(d => d.DirectDisplayID === id);
        if (!display) continue;

        const arrangement = display['arrangement-id'];
        if (screen.safeAreaInsets.top === 0) {
            external.push(arrangement);
            continue;
        }

        const bounds = frontApp.bounding_rects[`display-${arrangement}`];
        const appX = bounds ? bounds.origin[0] - display.frame.x : -1;
        if (appX < 0) continue;

        // Leave room for item padding and clearance at the notch.
        const pillWidth = Math.max(bounds.size[0], nextWidth);
        const available = screen.auxiliaryTopLeftArea.size.width - appX - pillWidth - 40;
        laptopLabel = fitLabel(track.replace(/\s+/g, ' ').trim(), available, measureLabel);
        if (laptopLabel) laptop = arrangement;
    }

    // Display indices start at 1. Masking to index 0 keeps an item off every display.
    return [external.join(',') || 0, laptop, laptopLabel].join('\n');
}

function renderedWidth(text) {
    if (text.drawing === 'off') return () => 0;
    const [family, style, size] = text.font.split(':');
    const descriptor = $.NSFontDescriptor.fontDescriptorWithFontAttributes($({
        [ObjC.unwrap($.NSFontFamilyAttribute)]: family,
        [ObjC.unwrap($.NSFontFaceAttribute)]: style,
    }));
    const font = $.NSFont.fontWithDescriptorSize(descriptor, Number(size));
    const attributes = $.NSDictionary.dictionaryWithObjectForKey(font, $.NSFontAttributeName);
    return value => {
        const attributed = $.CFAttributedStringCreate(null, $(value), attributes);
        const line = $.CTLineCreateWithAttributedString(attributed);
        const width = $.CTLineGetBoundsWithOptions(line, $.kCTLineBoundsUseGlyphPathBounds).size.width;
        return Math.floor(width + 1.5) + text.padding_left + text.padding_right;
    };
}

function fitLabel(label, available, width) {
    if (width(label) <= available) return label;

    const segmenter = new Intl.Segmenter(undefined, {granularity: 'grapheme'});
    let prefix = '';
    for (const {segment} of segmenter.segment(label)) {
        if (width(prefix + segment + '…') > available) break;
        prefix += segment;
    }
    return prefix ? prefix.trimEnd() + '…' : '';
}
JXA
) || exit 1

{
    IFS= read -r EXTERNAL_DISPLAYS
    IFS= read -r LAPTOP_DISPLAY
    IFS= read -r LAPTOP_LABEL
} <<EOF
$LAYOUT
EOF

[ "$(latest_playback_notice)" = "$PLAYBACK_NOTICE" ] || exit 0

if [ "$SENDER" = front_app_will_resize ]; then
    exec sketchybar --set apple_music_laptop display="$LAPTOP_DISPLAY" label="$LAPTOP_LABEL"
fi

set -- --set apple_music display="$EXTERNAL_DISPLAYS" label="$TRACK" drawing=on \
    --set apple_music_laptop display="$LAPTOP_DISPLAY" label="$LAPTOP_LABEL" drawing=on

if [ "$DRAWING" = on ] && [ "$TRACK" != "$DISPLAYED_TRACK" ]; then
    if [ "$ICON_COLOR" != 0xffffff ]; then
        sketchybar --animate quadratic 8 --set "$MUSIC_ITEMS" \
            icon.color=0x00ffffff label.color=0x00ffffff icon.y_offset=3 label.y_offset=3 || exit 1
        sleep 0.14
        if [ "$(latest_playback_notice)" != "$PLAYBACK_NOTICE" ]; then
            sketchybar --set "$MUSIC_ITEMS" icon.color=0x00ffffff label.color=0x00ffffff
            exit 0
        fi
    fi
    # Swap the invisible title and start its entrance in the same redraw.
    set -- --set "$MUSIC_ITEMS" icon.color=0x00ffffff label.color=0x00ffffff icon.y_offset=-3 label.y_offset=-3 \
        "$@" --animate sin 11 --set "$MUSIC_ITEMS" \
        icon.color=0xffffffff label.color=0xffffffff icon.y_offset=0 label.y_offset=0
else
    case "$SENDER:$ICON_COLOR" in
        display_change:0xffffffff|front_app_updated:0xffffffff) ;;
        *) set -- "$@" --animate sin 11 --set "$MUSIC_ITEMS" \
            icon.color=0xffffffff label.color=0xffffffff icon.y_offset=0 label.y_offset=0 ;;
    esac
fi

sketchybar "$@"
