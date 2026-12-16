#import "theme.typ": palette, fonts, mono-theme, jm-logo

#let horizontal-rule = block(
  above: 1.4em,
  below: 1.4em,
  line(length: 100%, stroke: 0.5pt + palette.border),
)

#let divider(..args) = horizontal-rule

#let content-to-string(content) = {
  if content == none {
    ""
  } else if type(content) == str {
    content
  } else if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  } else {
    ""
  }
}

/// Minimalist left-bar callout note block.
#let callout(title: none, body) = block(
  width: 100%,
  fill: palette.code-bg,
  stroke: (left: 1.5pt + palette.ink),
  inset: (left: 11pt, right: 10pt, y: 8.5pt),
  radius: (right: 2.5pt),
  above: 1.15em,
  below: 1.15em,
  {
    if title != none {
      text(size: 0.92em, weight: "semibold", fill: palette.fg)[#title]
      v(0.35em)
    }
    set par(spacing: 0.7em)
    text(fill: palette.ink, body)
  },
)

/// Two-column key-value metadata table with horizontal hairlines.
/// Accepts named arguments (`#kv(Status: "Draft", Owner: "Jakub")`)
/// and/or positional `(key, value)` pairs (`#kv(("Target Release", "v1.2"))`).
#let kv(..entries) = {
  let rows = ()
  for pair in entries.pos() {
    rows.push(box(inset: (right: 2em), text(size: 0.9em, weight: "medium", fill: palette.muted)[#pair.at(0)]))
    rows.push(text(size: 0.95em, fill: palette.ink)[#pair.at(1)])
  }
  for (k, v) in entries.named() {
    rows.push(box(inset: (right: 2em), text(size: 0.9em, weight: "medium", fill: palette.muted)[#k]))
    rows.push(text(size: 0.95em, fill: palette.ink)[#v])
  }
  block(width: 100%, above: 1.1em, below: 1.1em)[
    #show highlight.where(fill: palette.surface): h => h.body
    #grid(
      columns: (auto, 1fr),
      inset: (x: 0pt, y: 6pt),
      stroke: (x: none, y: 0.5pt + palette.border),
      fill: none,
      align: (left, left),
      ..rows,
    )
  ]
}

/// Horizontal monochrome strip of key metrics/numbers.
/// Accepts items as `(label: ..., value: ..., detail: ...)` dicts or `(label, value)` tuples.
#let stat-strip(..items) = {
  let list-items = items.pos()
  let cells = list-items.map(item => {
    let label = if type(item) == dictionary { item.at("label", default: "") } else { item.at(0) }
    let value = if type(item) == dictionary { item.at("value", default: "") } else { item.at(1) }
    let detail = if type(item) == dictionary { item.at("detail", default: none) } else if item.len() > 2 { item.at(2) } else { none }
    [
      #text(size: 8.2pt, fill: palette.muted)[#label]
      #v(0.25em)
      #text(size: 1.35em, weight: "semibold", tracking: -0.02em, fill: palette.fg, number-type: "lining", number-width: "tabular")[#value]
      #if detail != none {
        v(0.15em)
        text(size: 8pt, fill: palette.muted)[#detail]
      }
    ]
  })
  block(
    width: 100%,
    above: 1.15em,
    below: 1.15em,
    stroke: (y: 0.5pt + palette.border),
    inset: (y: 10pt),
  )[
    #grid(
      columns: (1fr,) * list-items.len(),
      column-gutter: 14pt,
      ..cells,
    )
  ]
}

/// Personal monochrome document template.
#let doc(
  title: none,
  subtitle: none,
  authors: (),
  keywords: (),
  date: none,
  abstract-title: auto,
  abstract: none,
  thanks: none,
  cols: 1,
  margin: (x: 2.5cm, y: 2.35cm),
  paper: "a4",
  lang: "en",
  region: none,
  font: fonts.sans,
  headingfont: auto,
  editorial: false,
  fontsize: 10.5pt,
  mathfont: none,
  codefont: fonts.mono,
  linestretch: 1.08,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  pagenumbering: "1",
  brand: false,
  brandlabel: none,
  toc: false,
  toc-depth: 3,
  toc-title: auto,
  running-header: false,
  cover: false,
  body,
) = {
  set document(
    title: title,
    keywords: keywords,
  )
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()

  let header-label = if type(running-header) == str or type(running-header) == content {
    running-header
  } else if running-header == true and title != none {
    title
  } else {
    none
  }

  set page(
    paper: paper,
    margin: margin,
    columns: cols,
    header: context {
      let page-num = counter(page).get().first()
      let min-page = if cover and title != none { 3 } else { 2 }
      if header-label != none and page-num >= min-page {
        block(width: 100%, inset: (bottom: 5pt), stroke: (bottom: 0.4pt + palette.border))[
          #text(size: 8pt, fill: palette.muted)[#header-label]
        ]
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      let is-cover = cover and title != none and page-num == 1
      let show-num = not is-cover and pagenumbering != none and pagenumbering != "none" and counter(page).final().first() > 1
      let show-brand = not is-cover and brand == true
      if show-num or show-brand {
        grid(
          columns: (1fr, auto),
          align: (left + horizon, right + horizon),
          if show-brand {
            if brandlabel != none {
              grid(
                columns: (auto, auto),
                column-gutter: 6pt,
                align: horizon,
                jm-logo(color: "#737373", height: 8.5pt),
                text(size: 8pt, fill: palette.soft)[#brandlabel],
              )
            } else {
              jm-logo(color: "#737373", height: 8.5pt)
            }
          } else { [] },
          if show-num {
            text(size: 8.5pt, fill: palette.muted)[
              #counter(page).display("1 / 1", both: true)
            ]
          } else { [] },
        )
      }
    },
  )

  set par(
    justify: false,
    leading: linestretch * 0.65em,
    spacing: 1.05em,
  )

  let resolved-region = if region != none {
    region
  } else if lang == "pl" {
    "PL"
  } else {
    "US"
  }

  let resolved-abstract-title = if abstract-title == auto {
    if lang == "pl" { "Streszczenie" } else { "Abstract" }
  } else {
    abstract-title
  }

  set text(
    font: font,
    size: fontsize,
    fill: palette.ink,
    lang: lang,
    region: resolved-region,
  )

  set terms(hanging-indent: 1.5em)

  let resolved-headingfont = if headingfont != auto {
    headingfont
  } else if editorial {
    fonts.serif
  } else {
    fonts.heading
  }

  let display-weight = if editorial { "regular" } else { "semibold" }
  let title-size = if editorial { 2.05 * fontsize } else { 1.95 * fontsize }
  let title-tracking = if editorial { -0.012em } else { -0.02em }
  let cover-size = if editorial { 2.45 * fontsize } else { 2.35 * fontsize }
  let cover-tracking = if editorial { -0.015em } else { -0.025em }
  let h1-size = if editorial { 1.62 * fontsize } else { 1.52 * fontsize }
  let h1-tracking = if editorial { -0.01em } else { -0.02em }
  let h2-size = if editorial { 1.33 * fontsize } else { 1.28 * fontsize }
  let h2-tracking = if editorial { -0.005em } else { -0.015em }
  let h3-font = if editorial { font } else { resolved-headingfont }

  show math.equation: set text(font: mathfont) if mathfont != none
  show heading: set text(font: resolved-headingfont, fill: palette.fg)
  show heading: set block(sticky: true)

  set heading(numbering: sectionnumbering)

  // Distinct typographic hierarchy & proximity spacing (size relative to fontsize to avoid Typst heading em compounding)
  show heading.where(level: 1): set text(size: h1-size, weight: display-weight, tracking: h1-tracking)
  show heading.where(level: 1): set par(leading: 0.55em)
  show heading.where(level: 1): set block(above: 24pt, below: 10pt)

  show heading.where(level: 2): set text(size: h2-size, weight: display-weight, tracking: h2-tracking)
  show heading.where(level: 2): set block(above: 22pt, below: 8.5pt)

  show heading.where(level: 3): set text(font: h3-font, size: 1.10 * fontsize, weight: "semibold", tracking: -0.01em)
  show heading.where(level: 3): set block(above: 18pt, below: 7.5pt)

  show heading.where(level: 4): set text(font: h3-font, size: 1.00 * fontsize, weight: "semibold", fill: palette.ink)
  show heading.where(level: 4): set block(above: 15pt, below: 6.5pt)

  // Clean monochrome links
  show link: it => {
    let color = if linkcolor != none {
      if type(linkcolor) == color { linkcolor } else { rgb(content-to-string(linkcolor)) }
    } else {
      palette.ink
    }
    underline(offset: 2pt, stroke: 0.45pt + palette.soft, text(fill: color, it))
  }
  show ref: set text(
    fill: if citecolor != none {
      if type(citecolor) == color { citecolor } else { rgb(content-to-string(citecolor)) }
    } else {
      palette.fg
    }
  )

  // Monochrome code highlighting
  set raw(theme: mono-theme)

  // Light inline code (Typst `raw` defaults to 0.8em; 1.125em yields 0.90x relative to surrounding text)
  show raw.where(block: false): set text(font: codefont, size: 1.125em, fill: palette.sub, features: (calt: 0))
  show raw.where(block: false): it => highlight(
    fill: palette.surface,
    radius: 2pt,
    extent: 1.5pt,
    it,
  )

  // Clean code blocks
  show raw.where(block: true): it => block(
    width: 100%,
    fill: palette.code-bg,
    stroke: 0.5pt + palette.border,
    inset: (x: 11pt, y: 9pt),
    radius: 3pt,
    above: 1.1em,
    below: 1.1em,
    breakable: true,
    {
      set par(leading: 0.55em, spacing: 0.5em)
      set block(above: 0pt, below: 0pt)
      // Cancel Typst's 0.8em raw baseline -> 0.85x relative to body (8.93pt at 10.5pt)
      set text(font: codefont, size: 1.0625em, features: (calt: 0))
      it
    },
  )

  // Quiet left-rule blockquote
  show quote.where(block: true): it => block(
    width: 100%,
    stroke: (left: 1.5pt + palette.quote-bar),
    inset: (left: 11pt, right: 0pt, y: 2pt),
    above: 1.15em,
    below: 1.15em,
    text(fill: palette.sub, it.body),
  )

  // Lists
  set list(indent: 0.9em, body-indent: 0.55em, spacing: 0.55em)
  set enum(indent: 0.9em, body-indent: 0.55em, spacing: 0.55em)

  // Clean horizontal-rule tables & restrained figure captions
  set table(
    inset: (x: 8pt, y: 6.5pt),
    stroke: (x: none, y: 0.5pt + palette.border),
    fill: none,
  )
  show table.cell.where(y: 0): set text(weight: "semibold", fill: palette.fg, size: 0.92em)
  show table: set align(left)
  show table: it => {
    show highlight.where(fill: palette.surface): h => h.body
    it
  }
  show figure: set block(above: 1.25em, below: 1.25em)
  show figure.where(kind: table): set align(left)
  show figure.caption: set text(size: 8.5pt, fill: palette.muted)

  // Optional cover page or compact split header
  if cover and title != none {
    let date-str = if date != none { content-to-string(date) } else { "" }
    let author-str = if authors != none and authors != () {
      authors.map(a => content-to-string(a.at("name", default: ""))).filter(p => p != "").join(", ")
    } else { "" }

    v(1fr)
    if brand == true {
      jm-logo(color: "#0a0a0a", height: 14pt)
      v(1.6em)
    }
    text(font: resolved-headingfont, size: cover-size, weight: display-weight, tracking: cover-tracking, fill: palette.fg, hyphenate: false)[#title]
    if subtitle != none {
      v(0.45em)
      text(size: 1.12em, fill: palette.muted, hyphenate: false)[#subtitle]
    }
    v(1.8em)
    line(length: 100%, stroke: 0.5pt + palette.border)
    v(0.8em)
    grid(
      columns: (1fr, auto),
      text(size: 9pt, fill: palette.sub)[#author-str],
      text(size: 9pt, fill: palette.muted)[#date-str],
    )
    if abstract != none {
      v(2em)
      text(size: 8.5pt, weight: "medium", fill: palette.muted)[#upper(resolved-abstract-title)]
      v(0.35em)
      text(fill: palette.sub)[#abstract]
    }
    v(2fr)
    pagebreak()
  } else if title != none or subtitle != none or date != none {
    let date-str = if date != none { content-to-string(date) } else { "" }

    block(width: 100%, above: 0pt, below: 1.8em)[
      #grid(
        columns: (1fr, auto),
        column-gutter: 1.5em,
        align: (left + bottom, right + bottom),
        [
          #if title != none {
            text(font: resolved-headingfont, size: title-size, weight: display-weight, tracking: title-tracking, fill: palette.fg, hyphenate: false)[
              #title
              #if thanks != none {
                footnote(thanks, numbering: "*")
                counter(footnote).update(n => n - 1)
              }
            ]
          }
          #if subtitle != none {
            if title != none {
              linebreak()
              v(0.2em)
            }
            text(size: 0.98em, fill: palette.muted, hyphenate: false)[#subtitle]
          }
        ],
        if date-str != "" {
          text(size: 8.5pt, fill: palette.muted)[#date-str]
        } else { [] },
      )
      #v(0.8em)
      #line(length: 100%, stroke: 0.5pt + palette.border)
    ]

    if abstract != none {
      block(
        width: 100%,
        inset: (bottom: 1.1em),
        below: 1.3em,
        stroke: (bottom: 0.5pt + palette.border),
      )[
        #text(size: 8.5pt, weight: "medium", fill: palette.muted)[#upper(resolved-abstract-title)]
        #v(0.3em)
        #text(fill: palette.sub)[#abstract]
      ]
    }
  }

  if toc {
    block(below: 1.6em)[
      #outline(title: toc-title, indent: auto, depth: toc-depth)
    ]
  }

  body
}
