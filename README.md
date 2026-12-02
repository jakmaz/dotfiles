# dotfiles

Personal configuration files for macOS

![Setup Image](images/nvim.png)

## Active

| Tool | Description |
|------|-------------|
| **atuin** | Shell history sync |
| **gitconfig** | Global Git configuration |
| **kanata** | Keyboard remapping with Colemak and hyper layers |
| **nushell** | Modern shell |
| **nvim** | Neovim with lazy.nvim |
| **rex** | My only terminal, with built-in multiplexing, Lua configuration, and a project session picker |
| **sketchybar** | Menu bar customization |
| **yazi** | File manager |

## Inactive / Not Used

| Tool | Description |
|------|-------------|
| **aerospace** | Tiling window manager |
| **ghostty** | Archived terminal configuration |
| **hammerspoon** | macOS automation |
| **karabiner** | Key remapping |
| **opencode** | AI assistant |
| **sesh** | Previous tmux session manager, replaced by the Rex picker |
| **tmux** | Previous terminal multiplexer, replaced by Rex |
| **yabai** | Tiling window manager |
| **zellij** | Terminal workspace manager |

## Workflow

This is a minimalist developer setup focused on simplicity and efficiency. I use Neovim as my primary editor with a Colemak keyboard layout on a custom mechanical keyboard for optimal typing comfort and reduced finger movement.

### Window Management

After experimenting with various tiling window managers including yabai and aerospace, I've settled on a simple single-screen workflow. Most tasks are handled with full-screen applications launched via keyboard shortcuts. For the rare occasions when multiple apps are needed simultaneously, I use Rectangle for basic window positioning.

### Keyboard Layout and Input Management

The keyboard setup uses **Kanata** for key mapping with a hyper layer system. When holding the hyper key, I enter sublayer selection mode where pressing specific keys activates different function groups:

- **Apps layer** - Quick launch for frequently used applications
- **Window management** - Controls for window positioning and switching
- **Capture layer** - Screenshot and screen recording tools using Shottr
- **System layer** - Volume, brightness, and system controls
- **Browse layer** - Direct links to websites and web tools
- **Music layer** - Media playback controls
- **Movement layer** - Advanced text navigation shortcuts
- **Raycast layer** - Quick access to Raycast extensions
- **AI layer** - ChatGPT and screenshot analysis
- **Files layer** - Quick access to folders and file management

## Setup

1. **Clone the repository:**

   ```bash
   git clone https://github.com/jakmaz/dotfiles.git ~/git/dotfiles
   ```

2. **Run setup script to create symlinks:**

   ```bash
   cd ~/git/dotfiles
   nu setup.nu
   ```

   This script symlinks the configurations listed in `setup.nu` and the CLI scripts to their expected locations (`~/.config/`, `$HOME`, and `~/.local/bin/`).

3. **Configure Hammerspoon (if using):**

   After stowing the dotfiles, you need to tell Hammerspoon to use the configuration file from the `.config` directory:

   ```bash
   defaults write org.hammerspoon.Hammerspoon MJConfigFile "~/.config/hammerspoon/init.lua"
   ```

### Manual Setup Required

Some app settings and hyper key shortcuts need to be configured manually on a new device:

#### Rex

- Enable **Remote Control** in **Settings > Server > Client Info** so the `Alt+S` project picker can switch sessions through the CLI.
- Configure appearance and the startup shell in Rex Settings. Lua configuration lives in `rex/init.lua`, with pinned session locations in `rex/projects.lua`.

#### AntiNote

- **Launch/toggle**: `Cmd+Ctrl+Alt+Shift+A`

#### Shottr

- **Full Screenshot**: `Cmd+Ctrl+Alt+Shift+M`
- **Window Screenshot**: `Cmd+Ctrl+Alt+Shift+N`
- **Area Screenshot**: `Cmd+Ctrl+Alt+Shift+E`
- **OCR Screenshot**: `Cmd+Ctrl+Alt+Shift+O`
- **Screen Recording**: `Ctrl+Shift+Cmd+Alt+Enter`

#### AI Raycast

- **Launch AI chat**: `Cmd+Ctrl+Alt+Shift+P`
