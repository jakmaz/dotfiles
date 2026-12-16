---
name: press
description:
  "Generate clean monochrome PDFs in Jakub Mazur's personal style (`press.nu` for Markdown/clipboard/text, or `@local/jakmaz:0.1.0` for rich native `.typ` documents). Use whenever the user asks to generate, export, or format Markdown, notes, reports, specs, or Typst documents into a PDF."
---

# Personal PDF & Document Generation

Two paths share one personal theme (`@local/jakmaz:0.1.0` — `Geist`, `Geist Mono`, optional `Geist Serif` editorial display headings, monochrome tokens, `JM` mark):

1. **Markdown / text / clipboard → `press.nu`** (fast path)
2. **Complex documents (reports, specs, multi-column, callouts, citations, cover pages) → native `.typ` importing `@local/jakmaz:0.1.0`**

## 1. Quick Markdown via `press.nu`

- Invoke `press.nu` directly rather than the `press` shell alias (non-interactive shells do not load `nushell/config.nu`).
- Default to `-n` (`--no-copy`) and an explicit `-o <path.pdf>` when creating workspace files so the user's clipboard is not overwritten unexpectedly. Omit `-n` only when the user asks to copy the PDF to the clipboard or save to `~/Downloads`.
- YAML frontmatter parsing is disabled (`gfm-yaml_metadata_block`). Pass header fields via flags instead of `---` blocks.

```bash
press.nu notes.md -n -o notes.pdf
printf '%s\n' "# Summary..." | press.nu -n -T "Summary" -d today -o summary.pdf
press.nu draft.md -p -n -o draft.pdf    # plain (no footer mark)
press.nu essay.md -e -n -o essay.pdf    # editorial Geist Serif display headings (Title, H1, H2)
press.nu --clip                         # clipboard -> ~/Downloads + copy PDF to clipboard
```

Flags: `-T/--title`, `-s/--subtitle`, `-d/--date` (`today` → `YYYY-MM-DD`), `-l/--lang` (`en`, `pl`, ...), `-p/--plain`, `-e/--editorial`, `--raw`, `-o/--out`, `-n/--no-copy`, `-r/--reveal`, `-O/--open`.

## 2. Rich Native Typst via `@local/jakmaz:0.1.0`

Use native `.typ` + `typst compile` when the document needs callouts, KPI/stat strips, key-value metadata tables, TOC, section numbering, running headers, cover pages, diagrams, or bibliographies.

```typst
#import "@local/jakmaz:0.1.0": doc, callout, kv, stat-strip

#show: doc.with(
  title: "Architecture Spec",
  subtitle: "Storage & Replication",
  date: "2026-12-16",
  brand: true,
  editorial: false, // set true for Geist Serif Title/H1/H2 + Geist H3/H4/body
  toc: true,
  sectionnumbering: "1.1",
  running-header: true,
)

#kv(Status: "Draft", Owner: "Jakub Mazur")

#stat-strip(
  (label: "P99 Latency", value: "14 ms", detail: "eu-central"),
  (label: "Throughput", value: "12.4k/s"),
)

#callout(title: "Note")[Important implementation caveat.]
```

Available `doc(...)` options beyond the Markdown defaults: `editorial` (`false`), `toc` (`false`), `toc-depth` (`3`), `sectionnumbering` (`none`), `running-header` (`false` | `true` | custom string), `cover` (`false`), `cols` (`1`), `brand` (`false`), `brandlabel` (`none`).

## 3. Layout & Restraint Rules

Align with `https://jakmaz.com/design.md` (monochrome Swiss minimalism) and protect whitespace:

- **One-pager = cut scope, not type:** Never shrink `fontsize` below `9.5pt`, reduce margins below `2cm`, or cram prose into `cols: 2` / narrow grids just to force two pages of material onto one sheet. Target ~25–35% open whitespace.
- **No duplicate explanations:** Never repeat the same facts across an intro paragraph, a `stat-strip`, a diagram, and body steps. Each element must add distinct value.
- **Single-column prose:** Keep explanations and mathematical derivations in 1 readable column (`~65–75` chars/line). Reserve multi-column grids for short side-by-side labels or compact comparisons.
- **Component discipline:**
  - `#stat-strip(...)`: strictly 3–4 concise quantitative metrics/KPIs — never generic conceptual summaries or feature cards.
  - `#callout(...)`: 1–3 sentences for one focused caveat or note — never a multi-bullet section wrapped in a shaded box (use a `==` heading instead).
  - Visual budget: on a short 1-page brief, pick **one** primary anchor (a clean diagram **or** a concise table) rather than stacking strip + diagram + table + large callout together.
- **Monochrome diagrams & labels:** On light paper, use quiet containers (`#ffffff` or `#fafafa` fill, `0.5pt` `#e5e5e5` border, optional `#171717` stroke for emphasis). Avoid large solid `#171717` black fill boxes and avoid em dashes (`—`) in headings, diagram labels, or microcopy.
- **Inspect rendered output:** For rich `.typ` layouts (especially one-pagers, tables, and custom diagrams), render pages to PNG (`typst compile file.typ page-{p}.png --ppi 144`) and visually verify spacing, table columns, and hierarchy before finishing.
