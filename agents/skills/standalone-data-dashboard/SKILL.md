---
name: standalone-data-dashboard
description: Build lightweight, standalone, zero-dependency interactive dashboards and data trackers using HTML5, Tailwind CSS (CDN), Alpine.js, and JSON or in-browser SQLite (sql.js WASM) with a clean shadcn/ui aesthetic. Use when turning research notes, comparison matrices, lead trackers, or benchmarks into an interactive web interface.
---

# Standalone Data Dashboard (Alpine.js + shadcn/ui)

Build single-page, zero-dependency interactive dashboards that allow humans to search, filter, compare, and act on structured datasets without needing build tools, node_modules, or server setups.

---

## Core Philosophy

1. **Zero Build Overhead:** Run directly in the browser via `open index.html` or `file://`. Always load Tailwind CSS and Alpine.js via CDN. Avoid npm, bundlers, and framework boilerplates for lightweight data analysis tasks.
2. **Data Architecture (JSON vs. SQLite WASM):**
   * **Tier A — Pure JSON / JS (Default):** For datasets under ~1,000 items (trackers, lead lists, decision matrices). Use `data.json` (canonical) and `data.js` (`window.DATASET = [...]`) for clean git diffs and instant offline `file://` execution.
   * **Tier B — In-Browser SQLite via `sql.js` (Relational / Heavy Datasets):** For multi-table relational data, complex aggregations, or large datasets (>1,000 rows). Load `sql-wasm.js` via CDN to run full client-side SQL queries (`SELECT`, `JOIN`, `GROUP BY`) directly in the browser with zero backend server.
3. **shadcn/ui Design Principles:** Minimalist, quiet, and functional. Favor clean zinc palettes, 1px subtle borders, tight typography, tabular numbers, and generous whitespace over saturated colors or heavy decorative gradients.
4. **Reliable Inline SVGs:** Never rely on runtime icon DOM injectors inside dynamic reactive loops (`x-for`). Use direct inline `<svg>` tags to ensure instant, glitch-free rendering.

---

## Data Layer Options

### Option 1: Standard JSON (Best for Trackers & Git Readability)
* `data.json`: Canonical dataset for human reading, editing, and version control.
* `data.js`: `window.DATASET = [...]` to prevent browser CORS blocks when opening via `file://`.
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
  * Background: `bg-zinc-50/60` (page), `bg-white` (cards, header, modals).
  * Borders: `border-zinc-200/80` or `border-zinc-100`.
  * Text: `text-zinc-900` (primary headings), `text-zinc-500` (muted labels), `text-zinc-600` (body).
  * Primary Actions: `bg-zinc-900 text-white hover:bg-zinc-800 shadow-sm rounded-md`.
* **Typography:** Clean sans-serif (`Inter` or system sans) paired with monospace (`JetBrains Mono` or `font-mono`) for numbers, prices, IDs, and tabular figures (`tabular-nums`).
* **Card Anatomy:**
  * Clean headers with normalized heights (`line-clamp-1` on titles) to maintain a symmetrical grid.
  * Metric strips (e.g. 3-column split stats with upper-caption labels and bold values).
  * Badges: Understated and compact (`text-[11px] px-2 py-0.5 rounded-full whitespace-nowrap`).
* **Dialogs & Overlays:**
  * Backdrop blur (`bg-black/50 backdrop-blur-sm`).
  * Structured content blocks, clear copyable code/draft areas, and prominent exit controls.
* **Toasts & Feedback:** Floating bottom-right notifications with subtle transition animations for copy or update actions.

---

## Designing the Alpine.js Logic

Adapt the Alpine application state to fit the specific dataset and user workflow rather than forcing a rigid template. Consider what interactions best serve the subject:

* **Search:** Multi-field string matching (names, descriptions, tags, notes) or SQL queries.
* **Filtering:** Segmented tabs for primary categories (e.g., location, status) alongside toggle chips for secondary tags (e.g., in-person, verified).
* **Sorting:** Dropdowns for sorting by rank/score, numerical metrics (price, distance, hours), or alphabetical order.
* **Actions:** Contextual 1-click clipboard helpers (e.g., email drafts, phone numbers, command lines) paired with instant toast confirmation.
* **Persistence (Optional):** Use `localStorage` when the user benefits from persisting status updates, checkboxes, or notes in-browser across page reloads.

---

## Workflow & Delivery

1. **Choose Data Engine:** Select pure JSON (default) or `sql.js` (for relational/complex datasets).
2. **Normalize Data:** Extract facts, notes, and metrics from markdown, CSVs, or research trajectories into structured JSON or SQLite schema.
3. **Build Interface (`index.html`):** Compose the Tailwind layout, attach Alpine reactivity, and ensure all icons are inline SVGs.
4. **Verify:** Confirm search, filter toggles, sort orders, modal dialogs, and copy actions operate smoothly.
5. **Clean up & Deliver:** Archive or remove redundant raw scratch files once data parity is confirmed, and provide instructions to open (`open index.html`).
