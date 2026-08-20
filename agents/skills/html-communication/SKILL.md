---
name: html-communication
description: Creates standalone, beautifully styled HTML mockups, visual specs, proposals, and variant comparisons using shadcn/ui aesthetic and Tailwind CDN for local preview.
---

# HTML Communication & Mockup Preview

Use this skill when the user requests a visual mockup, UI exploration, variant comparison, spec, or report presented as a standalone, previewable HTML document (NOT as production application code).

## Location & File Management

1. **Target Directory**: Always save files to `<project-root>/.scratch/<name>.html` (create `.scratch/` if it does not exist).
2. **Naming**: Use descriptive lowercase slug names, e.g. `.scratch/settings-view-variants.html` or `.scratch/auth-flow-spec.html`.
3. **Single Self-Contained File**: Keep the entire document within a single HTML file using CDN resources (no local bundler or build steps required).

## Design & Styling Guidelines (shadcn/ui Aesthetic)

- **Tailwind CSS CDN**: Include Tailwind via CDN configured with standard shadcn/ui color tokens (Zinc/Slate):
  ```html
  <script src="https://cdn.tailwindcss.com"></script>
  <script>
    tailwind.config = {
      darkMode: 'class',
      theme: {
        extend: {
          colors: {
            border: "hsl(var(--border))",
            background: "hsl(var(--background))",
            foreground: "hsl(var(--foreground))",
            card: {
              DEFAULT: "hsl(var(--card))",
              foreground: "hsl(var(--card-foreground))",
            },
            muted: {
              DEFAULT: "hsl(var(--muted))",
              foreground: "hsl(var(--muted-foreground))",
            },
            primary: {
              DEFAULT: "hsl(var(--primary))",
              foreground: "hsl(var(--primary-foreground))",
            },
          },
          borderRadius: {
            lg: "0.5rem",
            md: "calc(0.5rem - 2px)",
            sm: "calc(0.5rem - 4px)",
          }
        }
      }
    }
  </script>
  ```
- **Lucide Icons**: Include Lucide Icons via CDN:
  ```html
  <script src="https://unpkg.com/lucide@latest"></script>
  ```
  And initialize at the bottom: `<script>lucide.createIcons();</script>`.
- **Typography & Clean Layout**: Use clean system sans fonts (`font-sans`). Maintain clear visual hierarchy, thoughtful whitespace, and avoid overly dense or cluttered layouts.
- **Theming**: Default to clean dark mode or standard shadcn/ui light/dark themes (`bg-background text-foreground`).

## UI Mocks & Variant Comparison

When presenting multiple design options:
- **Real Styled Variants**: Render fully styled visual components, not placeholder descriptions.
- **Labeling**: Clearly label options as **Variant A**, **Variant B**, etc.
- **Side-by-Side or Tabs**: Provide an interactive tab bar or side-by-side comparison grid to allow switching between variants easily.
- **Minimal JS**: Use clean, lightweight vanilla JavaScript for interactive states (tabs, dialogs, accordions, toggles).

## Preview & Delivery Workflow

1. Write the `.html` file locally inside `.scratch/`.
2. Output a clickable link in the response using the `file://` URI scheme: `[Open Mockup](file:///absolute/path/to/.scratch/<name>.html)`.
3. Provide a brief summary of the variants/mockups and ask for user feedback or a selection.
4. If requested or helpful on macOS, open the file directly in the default browser:
   ```bash
   open .scratch/<name>.html
   ```
