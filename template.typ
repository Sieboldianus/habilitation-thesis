// template.typ — Layout engine for cumulative habilitation thesis

#let font-serif = ("Linux Libertine O", "Libertinus Serif")
#let font-sans = ("Source Sans 3", "Libertinus Sans")
#let color-link = rgb("#1e549f")
#let color-muted = luma(100)

#let habil-thesis(
  title: [],
  author: "",
  author-with-title: "",
  birth-info: "",
  faculty: "",
  university: "",
  subject: "",
  submission-date: "",
  defense-date: "",
  publication-date: "",
  urn: "urn:nbn:de:bsz:14-qucosa2-XXXXXX (pending)",
  repo-gitlab: "",
  repo-github: "",
  commit-sha: "",
  logo: none,
  dedication: none,
  abstract: none,
  print-mode: false,
  body,
) = {
  set document(
    title: "Geovisualizing Collective Perception: Integrating Opportunistic Data into the Planning Information Cycle",
    author: author,
    description: "Cumulative Habilitation Thesis, Faculty of Environmental Sciences, TU Dresden"
      + if commit-sha != "" { " [" + commit-sha + "]" } else { "" },
    keywords: (
      "Geovisual Analytics",
      "Landscape Perception",
      "Opportunistic Data",
      "Geosocial Media",
      "Spatial Planning",
      "SETS",
      "Privacy-by-Design",
      "HyperLogLog",
    ),
  )

  // State to track frontmatter vs. main body for running headers/footers
  let in-body = state("in-body", false)
  let in-abstract = state("in-abstract", false)

  set page(
    paper: "a4",
    margin: if print-mode {
      (inside: 2.8cm, outside: 2.2cm, top: 2.6cm, bottom: 2.6cm)
    } else {
      (x: 2.5cm, top: 2.6cm, bottom: 2.5cm)
    },
    header: context {
      if in-abstract.get() {
        set text(font: font-serif, size: 9pt, style: "italic", fill: color-muted)
        [Habilitation Thesis]
      } else if in-body.get() {
        let pg = counter(page).get().first()
        set text(font: font-serif, size: 9pt, fill: color-muted)
        if calc.even(pg) {
          [#pg #h(1fr) #author]
        } else {
          // Find current level-1 heading on or before this page
          let headings-before = query(selector(heading.where(level: 1)).before(here()))
          let headings-on-page = query(selector(heading.where(level: 1)).after(here())).filter(
            h => h.location().page() == pg
          )
          let current = if headings-on-page.len() > 0 {
            headings-on-page.first()
          } else if headings-before.len() > 0 {
            headings-before.last()
          } else {
            none
          }
          let h-label = if current != none {
            if current.numbering != none {
              let nums = counter(heading).at(current.location())
              [#numbering(current.numbering, ..nums) #current.body]
            } else {
              current.body
            }
          } else {
            []
          }
          [#h-label #h(1fr) #pg]
        }
      }
    },
    footer: context {
      if in-abstract.get() {
        set text(font: font-serif, size: 8.5pt, style: "italic", fill: color-muted)
        [TU Dresden, Faculty of Environmental Sciences, Institute of Cartography, 2025 #h(1fr) #author]
      }
    },
  )

  // Base typography (body)
  set text(
    font: font-serif,
    size: 11pt,
    lang: "en",
    fill: black,
  )
  set par(
    justify: true,
    leading: 0.62em,
    spacing: 0.65em,
    first-line-indent: (amount: 0.55cm, all: false),
  )

  // Headings (Sans-serif matching Word Segoe UI -> Source Sans 3)
  set heading(numbering: "1.1")
  show heading: set text(font: font-sans, fill: black)
  show heading.where(level: 1): it => {
    v(1.2em, weak: true)
    block(sticky: true, below: 0.75em)[
      #set text(size: 13pt, weight: "bold")
      #if it.numbering != none [
        #counter(heading).display(it.numbering)#h(0.5em)
      ]
      #it.body
    ]
  }
  show heading.where(level: 2): it => {
    v(1.0em, weak: true)
    block(sticky: true, below: 0.55em)[
      #set text(size: 11pt, weight: "semibold")
      #if it.numbering != none [
        #counter(heading).display(it.numbering)#h(0.5em)
      ]
      #it.body
    ]
  }

  // Links (subtle dark blue, accessible contrast)
  show link: it => {
    if type(it.dest) == str {
      text(fill: color-link)[#it]
    } else {
      it
    }
  }

  // Figures & Captions
  set figure(gap: 0.8em)
  show figure.caption: it => {
    set align(left)
    set par(justify: true, first-line-indent: 0pt, leading: 0.55em)
    set text(font: font-sans, size: 9pt)
    strong[#it.supplement #context it.counter.display(it.numbering).]
    [ ]
    it.body
  }

  // Footnotes
  set footnote.entry(
    separator: line(length: 30%, stroke: 0.4pt + color-muted),
    gap: 0.4em,
  )
  show footnote.entry: set text(size: 8.5pt)

  // Lists
  set list(indent: 0.5cm, body-indent: 0.4cm, spacing: 0.45em)
  set enum(indent: 0.5cm, body-indent: 0.4cm, spacing: 0.45em)

  // =========================================================================
  // 1. TITLE PAGE
  // =========================================================================
  page(header: none, footer: none)[
    #set par(first-line-indent: 0pt, justify: false)
    #set align(center)
    #if logo != none [
      #v(0.5cm)
      #logo
      #v(1.6cm)
    ] else [
      #v(2.5cm)
    ]

    #text(font: font-sans, size: 17pt, weight: "bold")[#title]

    #v(1.8cm)
    #text(font: font-sans, size: 12pt)[Habilitationsschrift]

    #v(1.6cm)
    #text(font: font-sans, size: 11pt)[
      zur Erlangung der \
      #emph[venia legendi] \
      für das Fachgebiet #subject
    ]

    #v(1.4cm)
    #text(font: font-sans, size: 11pt)[
      vorgelegt der \
      #faculty \
      der #university
    ]

    #v(1.4cm)
    #text(font: font-sans, size: 11pt)[
      von \
      #author-with-title \
      #birth-info
    ]

    #v(1.4cm)
    #text(font: font-sans, size: 11pt)[Dresden, 2025]
  ]

  // =========================================================================
  // 2. COLOPHON / PUBLICATION METADATA & LICENSE
  // =========================================================================
  if print-mode { pagebreak(to: "even") }
  page(header: none, footer: none)[
    #set par(first-line-indent: 0pt, justify: false, leading: 0.65em)
    #set text(font: font-sans, size: 9pt, fill: luma(40))
    #v(1fr)
    #strong[Geovisualizing Collective Perception: Integrating Opportunistic Data into the Planning Information Cycle] \
    Cumulative Habilitation Thesis (#emph[Habilitationsschrift]), #faculty, #university.

    #v(0.8em)
    #grid(
      columns: (110pt, 1fr),
      row-gutter: 4pt,
      [Submitted:], [#submission-date],
      [Defended:], [#defense-date],
      [Published online:], [#publication-date],
      [Archive URN:], [#urn],
      [Author ORCID:], [#link("https://orcid.org/0000-0003-1157-7967")[0000-0003-1157-7967]],
      [Source (GitLab):], [#link(repo-gitlab)[#repo-gitlab]],
      [Mirror (GitHub):], [#link(repo-github)[#repo-github]],
      ..if commit-sha != "" { ([Build Revision:], [Commit `#commit-sha`]) } else { () },
    )

    #v(1em)
    #strong[License & Copyright Notice] \
    © 2026 #author. Except for Figure 3 (© Eugen Ulmer KG, reproduced with permission; see caption for source link) and the external publisher articles referenced in the Appendix (accessible via their respective DOIs), this work is licensed under a #link("https://creativecommons.org/licenses/by/4.0/")[Creative Commons Attribution 4.0 International License (CC BY 4.0)]. \
    The Typst typesetting pipeline and build scripts are available separately under the MIT License in the source repository.
  ]

  // =========================================================================
  // 3. DEDICATION
  // =========================================================================
  if dedication != none {
    if print-mode { pagebreak(to: "odd") }
    page(header: none, footer: none)[
      #set align(center + horizon)
      #set par(first-line-indent: 0pt)
      #emph(dedication)
    ]
  }

  // =========================================================================
  // 4. ABSTRACT
  // =========================================================================
  if abstract != none {
    if print-mode { pagebreak(to: "odd") }
    in-abstract.update(true)
    page[
      #set par(first-line-indent: (amount: 0.55cm, all: false))
      #heading(level: 1, numbering: none, outlined: false)[Abstract]
      #abstract
    ]
    in-abstract.update(false)
  }

  // =========================================================================
  // 5. TABLE OF CONTENTS
  // =========================================================================
  if print-mode { pagebreak(to: "odd") }
  in-body.update(true)
  outline(
    title: [Contents],
    indent: auto,
    depth: 2,
  )
  pagebreak()

  // =========================================================================
  // 6. MAIN BODY + REFERENCES + APPENDIX
  // =========================================================================
  body
}

// Helper for Appendix paper placeholder pages
#let paper-placeholder(
  number: "",
  title: "",
  citation: [],
  venue: "",
  doi: "",
  version: "",
  license: "",
  data-links: (),
) = {
  pagebreak()
  block(
    width: 100%,
    inset: 14pt,
    stroke: 0.6pt + luma(180),
    radius: 3pt,
  )[
    #set par(first-line-indent: 0pt, justify: false)
    #text(font: font-sans, size: 10pt, weight: "bold", fill: color-muted)[#upper(number)]
    #v(0.3em)
    #text(font: font-sans, size: 13pt, weight: "bold")[#title]
    #v(0.8em)
    #line(length: 100%, stroke: 0.4pt + luma(200))
    #v(0.6em)

    #strong[Bibliographic Citation] \
    #citation

    #v(0.8em)
    #grid(
      columns: (125pt, 1fr),
      row-gutter: 6pt,
      [#strong[Publication Venue:]], [#venue],
      [#strong[Publisher DOI:]], [#link("https://doi.org/" + doi)[https://doi.org/#doi]],
      [#strong[Version / Access:]], [#version],
      [#strong[Copyright / License:]], [#license],
      ..if data-links.len() > 0 {
        (
          [#strong[Data & Code:]],
          [
            #for (i, item) in data-links.enumerate() {
              if i > 0 { linebreak() }
              link(item.url)[#item.label]
            }
          ],
        )
      } else { () },
    )

    #v(0.8em)
    #text(font: font-sans, size: 8.5pt, style: "italic", fill: color-muted)[
      Placeholder notice: To ensure copyright compliance and full PDF/A & PDF/UA-1 accessibility of this archival thesis monograph, the original publisher article is not embedded in this PDF. Please access the version of record via the active DOI link above.
    ]
  ]
}
