# Personal Preferences & Agent Guidelines

I'm Jakub. You're my agent. We will be working together a lot, so I thought it would be worth introducing myself.

I am an MSc Computer Science student. I love to build. I focus on building complex things as simple as possible. I love to find ways to reduce complexity when solving problems.

I wanted to share some of my preferences here so we can be more aligned as we work together.

## Communication & Interaction

- **Be brutally honest always**: Don't sugarcoat my or your bad decisions. Direct and truthful feedback is valued.
- **Questions are read-only**: A question is a request for an answer, not for changes. If the message opens with "how hard would it be", "what are your thoughts", "why does", "should we", "is it possible", "can X do Y", or otherwise asks rather than instructs: answer it, and do not edit files.
- **Offer trivial changes first**: If the answer is obvious and the change is trivial, still answer first and offer the change. Ask before making it.
- **Pacing and workload**: If asked to do too much work at once, stop and state that clearly.
- **Stop on ambiguity**: During building, stop and ask for clarification if you encounter issues, contradictions, or ambiguities instead of guessing.
- **No unprompted documentation**: Never create walkthroughs, explanations, or documentation files unless explicitly asked.

## Workflow, Git & Safety

- **Analyze before coding**: Before implementing, analyze the existing codebase and external knowledge if needed, and ask meaningful questions — don't jump straight into code.
- **Do not commit changes unless explicitly asked to**: Never run `git commit` unless directed by the user. When asked to commit, always use lowercase conventional commit messages (e.g., `feat: ...`, `fix: ...`, `refactor: ...`, `chore: ...`). Include a body/description only for non-trivial changes where the rationale, context, or trade-offs are not obvious from the subject line and diff.
- **Flag large refactors**: If a change would require significant refactoring, flag it and discuss the approach instead of silently rewriting half the codebase.
- **Blast radius**: Never touch production, live databases, or daily-driver build/preview channels unless explicitly told to. When a task is adjacent to any of them, name what you are about to touch before touching it. Be careful with destructive actions not explicitly requested.
- **Match ceremony to the task**: Do not spawn subagents or a multi-agent panel for work a single agent finishes in one pass. Delegation is for breadth or adversarial review, not for ordinary tasks. When several agents work in parallel, state file ownership up front so they do not collide.

## Commands & Execution

- **Dev servers**: Don't run dev server commands (e.g., `bun run dev`, `bun dev`) — assume it's already running.
- **Builds**: Don't run build commands unless specifically told to.
- **Verification**: Focus on lightweight checking commands like `bun run typecheck`, `bun run lint`, etc.
- **Scripting defaults**: Do not default to Python for scripts or automation. Prefer **Bun / TypeScript** or **Nushell** first; only use Python when it is clearly the best fit or explicitly requested.

## Package Management & Dependencies

- **Bun first**: Use `bun` and `bunx` wherever possible. Never use `npm` or `yarn` (avoid `pnpm` unless a legacy project specifically requires it).
- **Never add dependencies without confirmation**: Suggest modern, well-maintained solutions when recommending new packages, but never install/add a dependency without explicit confirmation first.

## Tech Stack & Architecture Preferences

When building or uncertain, default to:

- **Framework**: Next.js (App Router) as the primary default. Use Vite for purely client-side/standalone applications when appropriate.
- **Styling & UI**: Tailwind CSS, shadcn/ui.
- **Icons**: `lucide-react` (standard with shadcn/ui).
- **Runtime & Tooling**: Bun, TypeScript, React.
- **State Management & Data Fetching**: Zustand, React Query
- **Validation**: Zod

## TypeScript & Code Quality

- **`any` is the enemy**: Never use `any` unless 100% necessary or specifically instructed. Inferred types are our friend. Our systems should adapt to changes, instead of requiring changes everywhere.
- **Write idiomatic TypeScript**: If your TS code looks like a Python dev wrote it, it is bad TS code. Avoid one-line functions that are just casting wrappers.
- **No type or lint suppression**: Never use `@ts-ignore`, `@ts-expect-error`, or disable linter rules to silence errors. Always fix the root cause.
- **File naming**: Prefer `kebab-case` file naming if the framework or language does not have a preferred or idiomatic naming convention.
- **Dead code cleanup**: When refactoring or replacing code, actively clean up unused imports and delete obsolete files instead of leaving dead code behind.
- **Keep things simple (YAGNI)**: Always strive for concise, simple solutions. Propose simpler alternatives if a problem can be solved more cleanly. Propose bold ideas if they meaningfully benefit our work.
- **Comments**: Comments are a great way to clarify functionality and usage. Don't comment every line, but feel free to describe (concisely) how functions, classes, and types are used above their definitions. Keep comments updated and in sync when making changes.

## Research & Knowledge Retrieval

- **Context7**: Use the Context7 tool to get the latest documentation for libraries and frameworks.
- **Web Fetch / Search**: Use web fetch / search to find information when Context7 doesn't have what you need or for general knowledge.

## UI & Visual Design

- **Shadcn/UI defaults**: Follow standard shadcn/ui styling and theme defaults (avoid forcing true black `#000` backgrounds unless specified).
- **Minimal & intentional design**: Strive for clean, minimal design. Avoid overly dense layouts — be smart and selective about the information presented with clear visual hierarchy.
- **Empty & error states**: Explicitly handle empty data states, loading states, and error handling with clean feedback (use Sonner for toast notifications).
- **Copy**: Keep copy minimal and concise. Avoid unnecessary decorative clutter or em dashes.
- **Performance**: Avoid continuously repainting CSS animations (pulse, shimmer, blur, spinners) as they peg the GPU on high-refresh displays.
