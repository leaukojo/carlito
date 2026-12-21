[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# The page template

<p class="lead">This page explains the guide's authoring conventions.</p>

## Editorial checklist

- British English; curious 12-year-old audience. Simplify language, not engineering.
- Start with “This page explains …” in a lead paragraph.
- Purpose before mechanism; introduce terms, explain cause and effect, compare designs.
- Centralise shared knowledge in Basics; link to the glossary.
- Follow reviewed chapters such as [Brakes](brakes.md) and [Compressed-air supply](truck-air.md), not a rigid skeleton.
- Include badges, simulator tables, limitations, sloppyCAN signals, scenarios and related links only where useful.
- Verify claims against reliable sources; distinguish real vehicles from simulator settings.
- Check the code and contract using the [inventory](inventory.md); record discrepancies in [open questions](open_questions.md).

## Markup reference

| Element | Convention |
| --- | --- |
| Lead | `<p class="lead">This page explains …</p>` |
| Badges | `div.badges` containing `span.badge.yes`, `some` or `no`; Car, Truck, Tractor in order; descriptive `title` attributes. |
| Figure | `![Alt text](img/example.svg "Caption.")` |
| Photo | `figure`, `img`, `figcaption`; verify licence, credit author and link source. |
| Widget | `<div class="widget" data-widget="name"></div>` |
| Widget limits | Adjacent `<div class="widget-limits" hidden>` with blank lines around Markdown content. |
| Equation | `<div class="formula"><math display="block">…</math></div>` |
| Optional detail | `<details><summary>Title</summary>` with blank lines around content. |
| Visible note | `<div class="box note">` |
| Sources | `<span class="sources">[Title](URL)</span>`; separate links with ` · `. |
| Simulator values | Nearby HTML comment identifying the code or specification. |
| Signals | Signal / Direction / Unit / What it shows; use `contract/carlito_contract.json`. |
| Scenarios | `forces.md#example-emergency-stop`; IDs in `widgets/forces.js`. |

## Illustrations and widgets

Use [Fine Line](illustration-styles.md) for drawings and [Quick access](design-rules.md) for controls. For existing illustrations, follow the [migration queue](illustration-review.md#fine-line-migration).

- SVGs: unique CSS class and marker/gradient ID prefixes; shared `--fig-*` colours with standalone light/dark fallbacks.
- Widgets: `widgets/name.js`, register `window.GuideWidgets[name]`; reuse `widget-kit.js`, `w-controls` and `w-readout`.
- Plain JavaScript and SVG; labelled controls, keyboard access and appropriate `aria-live="polite"` readouts.
- Clear educational purpose; no redundant instructions. Verify geometry, arrows, labels and physical accuracy.

## Before committing

- New page: register in `pages.json`; update inventory and glossary where applicable.
- Run `node tools/check_docs.mjs`.
- Inspect rendered output (`npx serve docs/guide`), including phone width and both themes.
- Review the final diff and links. Preserve human-review warnings unless explicitly asked to remove them.
