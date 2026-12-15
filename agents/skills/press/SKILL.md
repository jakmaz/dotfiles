---
name: press
description:
  "Convert Markdown files, piped text, or clipboard content into clean monochrome Swiss PDFs using the user's personal `press.nu` CLI (`pandoc` + `typst` + `swiss.typ`). Use whenever the user asks to generate, export, or convert Markdown, notes, reports, or text into a PDF on macOS."
---

# Press (Markdown to PDF)

Use `~/.local/bin/press.nu` (on `PATH` as `press.nu`) instead of installing Python/Node PDF libraries or writing ad-hoc Pandoc/Typst scripts.

## Agent Rules

- Invoke `press.nu` directly rather than the `press` shell alias (non-interactive shells do not load `nushell/config.nu`).
- Default to `-n` (`--no-copy`) and an explicit `-o <path.pdf>` when creating workspace files so the user's clipboard is not overwritten unexpectedly. Omit `-n` only when the user asks to copy the PDF to the clipboard or save to `~/Downloads`.
- YAML frontmatter parsing is disabled (`gfm-yaml_metadata_block`). Do not write `---` metadata blocks; pass header fields with `-T`, `-s`, and `-d`.

## Common Usage

```bash
# Convert a Markdown file in place (no clipboard overwrite)
press.nu notes.md -n -o notes.pdf

# Pipe generated Markdown with optional header
printf '%s\n' "# Summary..." | press.nu -n -T "Summary" -d today -o summary.pdf

# Plain unbranded draft (no footer logo)
press.nu draft.md -p -n -o draft.pdf

# Convert clipboard to ~/Downloads and copy resulting PDF file to clipboard
press.nu --clip
```

## Flags

- `-T, --title <text>`: header title (also used as filename slug when reading stdin/clipboard without `-o`)
- `-s, --subtitle <text>`: header subtitle
- `-d, --date <text>`: header date (`today` expands to `YYYY-MM-DD`)
- `-p, --plain`: omit the footer logo
- `--raw`: plain-text mode (preserve single line breaks, ignore `$math$`)
- `-o, --out <path>`: output PDF path
- `-n, --no-copy`: skip copying output PDF to clipboard
- `-r, --reveal` / `-O, --open`: reveal in Finder / open in Preview
