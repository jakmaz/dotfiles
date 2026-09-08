---
name: standalone-data-dashboard
description: Build lightweight, standalone, zero-dependency interactive dashboards and data trackers using HTML5, Tailwind CSS (CDN), Alpine.js, and JSON or in-browser SQLite (sql.js WASM) with a clean shadcn/ui aesthetic. Use when turning research notes, comparison matrices, lead trackers, configs, or benchmarks into an interactive web interface.
---

# Standalone Data Dashboard (Alpine.js + shadcn/ui)

Build single-page, zero-dependency interactive dashboards that allow humans to search, filter, compare, and act on structured datasets without needing build tools, node_modules, or server setups.

---

## Core Philosophy

1. **Zero Build Overhead & Direct Ingestion:** Run directly in the browser via `open index.html` or `file://`. Always load Tailwind CSS and Alpine.js via CDN. Avoid npm, bundlers, or intermediate Python/Node generator scripts—whenever visualizing an existing config or data file, parse it directly in client-side JavaScript so the human can edit the file and simply refresh the browser.
2. **Data Architecture (JSON vs. SQLite WASM):**
   * **Tier A — Pure JSON / JS / Text Configs (Default):** For datasets under ~1,000 items (trackers, lead lists, decision matrices, keyboard layouts). Use `data.json` or parse the source text directly with client-side JS, providing an embedded `<script type="text/plain">` fallback for offline `file://` execution.
   * **Tier B — In-Browser SQLite via `sql.js` (Relational / Heavy Datasets):** For multi-table relational data, complex aggregations, or large datasets (>1,000 rows). Load `sql-wasm.js` via CDN to run full client-side SQL queries (`SELECT`, `JOIN`, `GROUP BY`) directly in the browser with zero backend server.
3. **shadcn/ui Minimalist Restraint:**
   * **Strictly No Emojis:** Never use emojis for tabs, category headers, keycaps, or status pills. Use crisp typography or subtle monochrome inline SVGs.
   * **Ban the Rainbow:** Avoid mapping categories or tags to dozens of bright hues (blue, green, purple, yellow, pink). True shadcn aesthetic relies on monochromatic zinc contrast—hierarchy comes from font weight, border subtlety, and surface opacity.
   * **High Signal-to-Noise (Quiet Defaults):** Do not fill inactive, unassigned, or default items with duplicate or noisy labels. Keep inactive states visually quiet so the human's eye is drawn immediately to active, meaningful data.
   * **Clean Layout Discipline:** Rely on crisp, predictable grids and flex layouts. Avoid arbitrary tilts, heavy 3D skews, or exaggerated decorative shadows.
4. **Reliable Inline SVGs:** Never rely on runtime icon DOM injectors inside dynamic reactive loops (`x-for`). Use direct inline `<svg>` tags to ensure instant, glitch-free rendering.

---

## Data Layer Options

### Option 1: Standard JSON or Direct Client Parsing (Best for Trackers & Configs)
* `data.json` or direct source file (e.g. `.kbd`, `.yaml`, `.toml`, `.csv`): Canonical data for human reading and editing.
* Parse directly in client-side JavaScript (`fetch('source.ext?t=' + Date.now())`).
* Provide a fallback (e.g. `data.js` via `window.DATASET = [...]` or embedded `<script type="text/plain" id="fallback-data">`) to prevent browser CORS blocks when opening via `file://`.
* Queried in Alpine via native JavaScript methods (`.filter()`, `.sort()`, `.map()`).

### Option 2: In-Browser SQLite via `sql.js` (Best for Relational / Large Data)
* Include CDN: `<script src="https://cdnjs.cloudflare.com/ajax/libs/sql.js/1.8.0/sql-wasm.js"></script>`
* Load a `.sqlite` / `.db` binary or initialize schema & insert records dynamically from SQL scripts.
* Query in Alpine using `const results = db.exec("SELECT ... FROM ... WHERE ...")`.
* Ideal when you need:
  - Multi-table joins (e.g. `providers` JOIN `reviews` JOIN `pricing_tiers`).
  - Full-text search or complex SQL aggregation (`AVG()`, `COUNT() GROUP BY`).
  - An interactive in-browser SQL query box for power users.

---

## Design & Styling Guidelines

* **Palette:** Base in neutral zinc/slate tones:
  * **Dark Mode (Preferred for tools/visualizers):**
    * Background: `bg-zinc-950` (page), `bg-zinc-900/60` (cards, containers, modals).
    * Borders: `border-zinc-800` or `border-zinc-800/60`.
    * Active / Primary: `text-zinc-100 bg-zinc-800 border-zinc-700`.
    * Muted / Secondary: `text-zinc-400 border-zinc-800`.
    * Inactive / Quiet: `text-zinc-600 border-zinc-800/40 bg-zinc-950/40`.
  * **Light Mode:**
    * Background: `bg-zinc-50/60` (page), `bg-white` (cards, header, modals).
    * Borders: `border-zinc-200/80` or `border-zinc-100`.
    * Text: `text-zinc-900` (primary), `text-zinc-500` (muted labels), `text-zinc-600` (body).
    * Primary Actions: `bg-zinc-900 text-white hover:bg-zinc-800 shadow-sm rounded-md`.
* **Typography:** Clean sans-serif (`Inter` or system sans) paired with monospace (`JetBrains Mono` or `font-mono`) for keys, numbers, commands, and tabular figures (`tabular-nums`).
* **Tabs & Filters:** Segmented control style (`bg-zinc-900 border border-zinc-800 p-1 rounded-lg`) with quiet pill buttons (`text-zinc-400 hover:text-zinc-200 active:bg-zinc-800 active:text-zinc-100`).
* **Card Anatomy:**
  * Clean headers with normalized heights (`line-clamp-1` on titles) to maintain a symmetrical grid.
  * Metric strips (e.g. 3-column split stats with upper-caption labels and bold values).
  * Badges: Understated, monochromatic, and compact (`text-[11px] px-2 py-0.5 rounded border border-zinc-800 bg-zinc-900 text-zinc-400`).
* **Dialogs & Overlays:**
  * Backdrop blur (`bg-black/50 backdrop-blur-sm`).
  * Structured content blocks, clear copyable code/draft areas, and prominent exit controls.
* **Toasts & Feedback:** Floating bottom-right notifications with subtle transition animations for copy or update actions.

---

## Designing the Alpine.js Logic

Adapt the Alpine application state to fit the specific dataset and user workflow rather than forcing a rigid template:

* **Search:** Multi-field string matching (names, descriptions, tags, notes) or SQL queries.
* **Filtering:** Segmented tabs for primary categories alongside toggle chips for secondary tags.
* **Sorting:** Dropdowns or column clicks for sorting by rank/score, numerical metrics, or alphabetical order.
* **Actions:** Contextual 1-click clipboard helpers (e.g., email drafts, phone numbers, command lines) paired with instant toast confirmation.
* **Persistence (Optional):** Use `localStorage` when the user benefits from persisting status updates, checkboxes, or notes in-browser across page reloads.

---

## Workflow & Delivery

1. **Choose Ingestion Strategy:** Pure client-side parsing (default for configs/JSON) or `sql.js` (for relational/complex datasets). Avoid external build scripts when possible.
2. **Build Interface (`index.html`):** Compose the Tailwind layout, attach Alpine reactivity, ensure monochromatic restraint (no emojis, no rainbow colors), and verify quiet inactive states.
3. **Verify:** Confirm search, layer/filter toggles, sort orders, and interactive previews operate smoothly.
4. **Clean up & Deliver:** Keep the directory free of redundant scratch or generator files, and provide instant instructions to open (`open index.html`).
