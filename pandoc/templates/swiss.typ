// Monochrome Swiss / Typst-clean Pandoc template (jakmaz.com aesthetic)

#set terms(hanging-indent: 1.5em)

#let horizontalRule = block(
  above: 1.4em,
  below: 1.4em,
  line(length: 100%, stroke: 0.5pt + rgb("#e5e5e5")),
)
#let divider(..args) = horizontalRule

#show figure.where(kind: table): set figure.caption(position: $if(table-caption-position)$$table-caption-position$$else$top$endif$)
#show figure.where(kind: image): set figure.caption(position: $if(figure-caption-position)$$figure-caption-position$$else$bottom$endif$)

$if(highlighting-definitions)$
$highlighting-definitions$

$endif$
$if(csl-settings)$
#show <refs>: set par(
$if(csl-hanging-indent)$
  hanging-indent: $csl-hanging-indent$,
$endif$
$if(csl-entry-spacing)$
  spacing: $csl-entry-spacing$,
$endif$
)

$endif$
$if(smart)$
$else$
#set smartquote(enabled: false)

$endif$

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

#let mono-theme = bytes("<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">
<plist version=\"1.0\">
<dict>
  <key>name</key><string>Swiss Monochrome</string>
  <key>settings</key>
  <array>
    <dict>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#171717</string>
        <key>background</key><string>#fafafa</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>comment, punctuation.definition.comment</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#a3a3a3</string>
        <key>fontStyle</key><string>italic</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>string, constant.numeric, constant.language, constant.character, markup.inline.raw</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#737373</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>keyword, storage.type, storage.modifier, entity.name.tag, support.type.property-name</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#0a0a0a</string>
        <key>fontStyle</key><string>bold</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>entity.name.function, entity.name.type, support.function, variable.function</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#171717</string>
        <key>fontStyle</key><string>bold</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>keyword.operator, punctuation, meta.brace</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#525252</string>
      </dict>
    </dict>
  </array>
</dict>
</plist>")

#let jm-logo(color: "#737373", height: 8.5pt) = image(
  bytes(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"12.85 36.37 109.77 62.72\">"
    + "<g transform=\"matrix(1.0453968,0,0,1.0453968,-3.0748757,-3.0748768)\">"
    + "<path fill=\"" + color + "\" d=\"m 90.233331,97.733332 14.999999,-29.999999 15,29.999999 z\"/>"
    + "<path fill=\"" + color + "\" d=\"M 60.233333,97.733332 H 75.233334 L 97.733335,52.733333 90.233334,37.733335 Z\"/>"
    + "<path fill=\"" + color + "\" d=\"m 15.233335,97.733332 7.5,-15 15,2e-6 22.499998,-44.999999 7.5,14.999998 -22.499999,44.999999 z\"/>"
    + "</g></svg>"
  ),
  format: "svg",
  height: height,
)

#let conf(
  title: none,
  subtitle: none,
  authors: (),
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  margin: (x: 2.5cm, y: 2.35cm),
  paper: "a4",
  lang: "en",
  region: "US",
  font: ("Geist", "SF Pro Text", "Helvetica Neue", "Apple Color Emoji"),
  headingfont: ("Geist", "SF Pro Display", "Helvetica Neue", "Apple Color Emoji"),
  fontsize: 10.5pt,
  mathfont: none,
  codefont: ("JetBrains Mono", "SF NS Mono", "Menlo"),
  linestretch: 1.08,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  pagenumbering: "1",
  brand: false,
  brandlabel: none,
  doc,
) = {
  let fg = rgb("#0a0a0a")
  let body-ink = rgb("#171717")
  let sub-ink = rgb("#525252")
  let muted = rgb("#737373")
  let border = rgb("#e5e5e5")
  let surface = rgb("#f7f7f7")

  set document(
    title: title,
    keywords: keywords,
  )
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()

  set page(
    paper: paper,
    margin: margin,
    columns: cols,
    footer: context {
      let show-num = pagenumbering != none and pagenumbering != "none" and counter(page).final().first() > 1
      let show-brand = brand == true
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
                text(size: 8pt, fill: rgb("#a3a3a3"))[#brandlabel],
              )
            } else {
              jm-logo(color: "#737373", height: 8.5pt)
            }
          } else { [] },
          if show-num {
            text(size: 8.5pt, fill: muted)[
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

  set text(
    font: font,
    size: fontsize,
    fill: body-ink,
    lang: lang,
    region: region,
  )

  show math.equation: set text(font: mathfont) if mathfont != none
  show heading: set text(font: headingfont, fill: fg)
  show heading: set block(sticky: true)

  set heading(numbering: sectionnumbering)

  // Distinct Swiss typographic scale & breathing room (above > spacing > below)
  show heading.where(level: 1): set text(size: 1.65em, weight: "semibold", tracking: -0.025em)
  show heading.where(level: 1): set par(leading: 0.55em)
  show heading.where(level: 1): set block(above: 28pt, below: 12pt)

  show heading.where(level: 2): set text(size: 1.32em, weight: "semibold", tracking: -0.015em)
  show heading.where(level: 2): set block(above: 28pt, below: 10pt)

  show heading.where(level: 3): set text(size: 1.08em, weight: "semibold", tracking: -0.01em)
  show heading.where(level: 3): set block(above: 22pt, below: 9.5pt)

  show heading.where(level: 4): set text(size: 1.0em, weight: "semibold", fill: body-ink)
  show heading.where(level: 4): set block(above: 18pt, below: 8pt)

  // Clean monochrome links
  show link: it => {
    let color = if linkcolor != none {
      if type(linkcolor) == color { linkcolor } else { rgb(content-to-string(linkcolor)) }
    } else {
      body-ink
    }
    underline(offset: 2pt, stroke: 0.45pt + rgb("#a3a3a3"), text(fill: color, it))
  }
  show ref: set text(
    fill: if citecolor != none {
      if type(citecolor) == color { citecolor } else { rgb(content-to-string(citecolor)) }
    } else {
      fg
    }
  )

  // Monochrome code highlighting
  set raw(theme: mono-theme)

  // Light inline code
  show raw.where(block: false): it => box(
    fill: surface,
    inset: (x: 3pt, y: 0pt),
    outset: (y: 2pt),
    radius: 2pt,
    text(font: codefont, size: 0.87em, fill: sub-ink, features: (calt: 0), it),
  )

  // Clean code blocks
  show raw.where(block: true): it => block(
    width: 100%,
    fill: rgb("#fafafa"),
    stroke: 0.5pt + border,
    inset: (x: 11pt, y: 9pt),
    radius: 3pt,
    above: 1.1em,
    below: 1.1em,
    breakable: true,
    {
      set par(leading: 0.55em, spacing: 0.5em)
      set block(above: 0pt, below: 0pt)
      set text(font: codefont, size: 0.85em, features: (calt: 0))
      it
    },
  )

  // Quiet left-rule blockquote
  show quote.where(block: true): it => block(
    width: 100%,
    stroke: (left: 1.5pt + rgb("#d4d4d4")),
    inset: (left: 11pt, right: 0pt, y: 2pt),
    above: 1.15em,
    below: 1.15em,
    text(fill: sub-ink, it.body),
  )

  // Natural Typst-style lists with breathing room
  set list(indent: 0.9em, body-indent: 0.55em, spacing: 0.55em)
  set enum(indent: 0.9em, body-indent: 0.55em, spacing: 0.55em)

  // Clean horizontal-rule tables
  set table(
    inset: (x: 8pt, y: 6.5pt),
    stroke: (x: none, y: 0.5pt + border),
    fill: none,
  )
  show table.cell.where(y: 0): set text(weight: "semibold", fill: fg, size: 0.92em)
  show table: set align(left)
  show figure.where(kind: table): set block(width: 100%, above: 1.2em, below: 1.2em)

  // Lightweight optional CLI header (title + subtitle left, date right)
  if title != none or subtitle != none or date != none {
    let date-str = if date != none { content-to-string(date) } else { "" }

    block(width: 100%, above: 0pt, below: 1.8em)[
      #grid(
        columns: (1fr, auto),
        column-gutter: 1.5em,
        align: (left + bottom, right + bottom),
        [
          #if title != none {
            text(font: headingfont, size: 1.8em, weight: "semibold", tracking: -0.025em, fill: fg, hyphenate: false)[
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
            text(size: 0.98em, fill: muted, hyphenate: false)[#subtitle]
          }
        ],
        if date-str != "" {
          text(size: 8.5pt, fill: muted)[#date-str]
        } else { [] },
      )
      #v(0.8em)
      #line(length: 100%, stroke: 0.5pt + border)
    ]

    if abstract != none {
      block(
        width: 100%,
        inset: (bottom: 1.1em),
        below: 1.3em,
        stroke: (bottom: 0.5pt + border),
      )[
        #text(size: 8.5pt, weight: "medium", fill: muted)[#upper(abstract-title)]
        #v(0.3em)
        #text(fill: sub-ink)[#abstract]
      ]
    }
  }

  doc
}

$for(header-includes)$
$header-includes$

$endfor$
#show: doc => conf(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(author)$
  authors: (
$for(author)$
$if(author.name)$
    ( name: [$author.name$],
      affiliation: [$author.affiliation$],
      email: [$author.email$] ),
$else$
    ( name: [$author$],
      affiliation: "",
      email: "" ),
$endif$
$endfor$
    ),
$endif$
$if(keywords)$
  keywords: ($for(keywords)$"$keywords/nowrap$"$sep$,$endfor$),
$endif$
$if(date)$
  date: [$date$],
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
$if(region)$
  region: "$region$",
$endif$
$if(abstract-title)$
  abstract-title: [$abstract-title$],
$endif$
$if(abstract)$
  abstract: [$abstract$],
$endif$
$if(thanks)$
  thanks: [$thanks$],
$endif$
$if(margin-x)$
  margin: (x: $margin-x$, y: $if(margin-y)$$margin-y$$else$2.35cm$endif$),
$elseif(margin)$
  margin: ($for(margin/pairs)$$margin.key$: $margin.value$,$endfor$),
$endif$
$if(papersize)$
  paper: "$papersize$",
$endif$
$if(mainfont)$
  font: ("$mainfont$", "Apple Color Emoji"),
$endif$
$if(fontsize)$
  fontsize: $fontsize$,
$endif$
$if(mathfont)$
  mathfont: ($for(mathfont)$"$mathfont$",$endfor$),
$endif$
$if(codefont)$
  codefont: ($for(codefont)$"$codefont$",$endfor$),
$endif$
$if(linestretch)$
  linestretch: $linestretch$,
$endif$
$if(section-numbering)$
  sectionnumbering: "$section-numbering$",
$endif$
  pagenumbering: $if(page-numbering)$"$page-numbering$"$else$"1"$endif$,
$if(brand)$
  brand: $brand$,
$endif$
$if(brand-label)$
  brandlabel: [$brand-label$],
$endif$
$if(linkcolor)$
  linkcolor: [$linkcolor$],
$endif$
$if(citecolor)$
  citecolor: [$citecolor$],
$endif$
$if(filecolor)$
  filecolor: [$filecolor$],
$endif$
  cols: $if(columns)$$columns$$else$1$endif$,
  doc,
)

$for(include-before)$
$include-before$

$endfor$
$if(toc)$
#outline(
  title: auto,
  depth: $toc-depth$
);
$endif$

$body$

$if(citations)$
$for(nocite-ids)$
#cite(label("${it}"), form: none)
$endfor$
$if(csl)$

#set bibliography(style: "$csl$")
$elseif(bibliographystyle)$

#set bibliography(style: "$bibliographystyle$")
$endif$
$if(bibliography)$

#bibliography(($for(bibliography)$"$bibliography$"$sep$,$endfor$)$if(full-bibliography)$, full: true$endif$)
$endif$
$endif$
$for(include-after)$

$include-after$
$endfor$
