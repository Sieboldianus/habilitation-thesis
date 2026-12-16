// template.typ — Layout engine for cumulative habilitation thesis

#let font-serif = ("Linux Libertine O", "Libertinus Serif")
#let font-sans = "Source Sans 3"
#let color-link = rgb("#1e549f")
#let color-muted = luma(100)
#let bare(key) = [#box(cite(key, form: "author")) #box(cite(key, form: "year"))]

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
  summary-de: none,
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

  let in-body = state("in-body", false)

  set page(
    paper: "a4",
    margin: if print-mode {
      (inside: 3.5cm, outside: 3.0cm, top: 2.8cm, bottom: 2.8cm)
    } else {
      (x: 3.3cm, top: 2.8cm, bottom: 2.7cm)
    },
    header: context {
      if in-body.get() {
        let pg = counter(page).get().first()
        set text(font: font-serif, size: 9pt, fill: color-muted)
        if calc.even(pg) {
          [#pg #h(1fr) #author]
        } else {
          let headings-before = query(selector(heading.where(level: 1)).before(here()))
          let headings-top = query(selector(heading.where(level: 1)).after(here())).filter(
            h => h.location().page() == pg and h.location().position().y < 5cm
          )
          let current = if headings-top.len() > 0 {
            headings-top.first()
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
          } else { [] }
          [#h-label #h(1fr) #pg]
        }
      }
    },
  )

  set text(font: font-serif, size: 11.5pt, lang: "en", fill: black)
  set par(
    justify: true,
    leading: 0.72em,
    spacing: 0.75em,
    first-line-indent: (amount: 0.55cm, all: false),
  )

  set heading(numbering: "1.1")
    show heading: set text(font: font-sans, fill: black)

    show link: it => {
      if type(it.dest) == str {
        text(fill: color-link)[#it]
      } else {
        it
      }
    }

    set figure(gap: 0.8em)
    set footnote.entry(
      separator: line(length: 30%, stroke: 0.4pt + color-muted),
      gap: 0.4em,
    )
    set list(indent: 0.5cm, body-indent: 0.4cm, spacing: 0.45em)
    set enum(indent: 0.5cm, body-indent: 0.4cm, spacing: 0.45em)

  // Mehr Luft um Überschriften, Listen & Abbildungen
  show heading.where(level: 1): it => {
    v(1.6em, weak: true)
    block(sticky: true, below: 0.9em)[
      #set text(size: 13.5pt, weight: "bold")
      #if it.numbering != none [#counter(heading).display(it.numbering)#h(0.5em)]
      #it.body
    ]
  }
  show heading.where(level: 2): it => {
    v(1.3em, weak: true)
    block(sticky: true, below: 0.65em)[
      #set text(size: 11.5pt, weight: "semibold")
      #if it.numbering != none [#counter(heading).display(it.numbering)#h(0.5em)]
      #it.body
    ]
  }

  show figure: it => {
    v(1.1em, weak: true)
    it
    v(1.2em, weak: true)
  }
  show figure.caption: it => {
    set align(left)
    set par(justify: true, first-line-indent: 0pt, leading: 0.58em)
    set text(font: font-sans, size: 8.8pt, fill: luma(45))
    strong[#it.supplement #context it.counter.display(it.numbering).]
    [ ]
    it.body
  }

  show list: it => { v(0.45em, weak: true); it; v(0.45em, weak: true) }
  show enum: it => { v(0.45em, weak: true); it; v(0.45em, weak: true) }

  // Sauberer Abstand zwischen Fußnotenziffer und URL/Text
  show footnote.entry: it => {
    let loc = it.note.location()
    let num = numbering("1", ..counter(footnote).at(loc))
    set text(size: 8.5pt)
    set par(first-line-indent: 0pt, hanging-indent: 0.9em, leading: 0.55em)
    [#super(num)#h(0.35em)#it.note.body]
  }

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
    #strong[Geovisualizing Collective Perception: \ Integrating Opportunistic Data into the Planning Information Cycle] \
    Cumulative Habilitation Thesis (#emph[Habilitationsschrift]), Fakultät Umweltwissenschaften, \ Technische Universität Dresden.

    #v(0.8em)
    #grid(
      columns: (92pt, 1fr),
      row-gutter: 4pt,
      [Submitted:], [#submission-date],
      [Defended:], [#defense-date],
      [Published online:], [#publication-date],
      [Archive (Qucosa):], [#urn],
      [Author ORCID:], [#link("https://orcid.org/0000-0003-1157-7967")[0000-0003-1157-7967]],
      [Source (GitLab):], [#link(repo-gitlab)[#repo-gitlab]],
      [Mirror (GitHub):], [#link(repo-github)[#repo-github]],
      ..if commit-sha != "" { ([Build Revision:], [Commit #raw(commit-sha)]) } else { () },
    )

    #v(1em)
    #strong[License] \
    This work is licensed under a #link("https://creativecommons.org/licenses/by/4.0/")[Creative Commons Attribution 4.0 International License (CC BY 4.0)] by #author (2026).

    #v(0.4em)
    #emph[Exceptions:] Figure 3 is reproduced with permission from Eugen Ulmer KG (© Eugen Ulmer KG; see figure caption for full source and publisher link). The original peer-reviewed articles referenced in the Appendix remain subject to their respective publishers' copyrights and are accessible via their DOIs.

    #v(0.4em)
    The Typst typesetting templates, scripts, and CI/CD pipeline in the source repository are licensed separately under the MIT License.

    #v(0.8em)
        #strong[Typesetting & AI Disclosure] \
        This archival edition was typeset in Typst via an automated CI/CD pipeline (source code publicly available in the repository above). Generative AI tools were used strictly as technical assistance for language proofreading, typo correction, bibliography migration, and Typst/CI pipeline development. All scientific content, conceptual frameworks, analyses, and conclusions were conceived and authored independently by the author, who assumes full responsibility for the work.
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
    // 4. TABLE OF CONTENTS (before Abstract & German Summary)
    // =========================================================================
    if print-mode { pagebreak(to: "odd") }
    page(header: none, footer: none)[
      #outline(
        title: [Contents],
        indent: auto,
        depth: 2,
      )
    ]

    // =========================================================================
    // 5. ABSTRACT & GERMAN SUMMARY
    // =========================================================================
    if abstract != none {
      if print-mode { pagebreak(to: "odd") }
      page(
        header: {
          set text(font: font-serif, size: 9pt, style: "italic", fill: color-muted)
          [Habilitation Thesis]
        },
        footer: {
          set text(font: font-serif, size: 8.5pt, style: "italic", fill: color-muted)
          [TU Dresden, Faculty of Environmental Sciences, Institute of Cartography, 2025 #h(1fr) #author]
        },
      )[
        #set par(first-line-indent: (amount: 0.55cm, all: false))
        #heading(level: 1, numbering: none, outlined: true)[Abstract]
        #abstract
      ]
    }

    if summary-de != none {
      if print-mode { pagebreak(to: "odd") }
      page(
        header: {
          set text(font: font-serif, size: 9pt, style: "italic", fill: color-muted)
          [Zusammenfassung der Habilitationsschrift #h(1fr) #author]
        },
        footer: {
          set text(font: font-serif, size: 8.5pt, style: "italic", fill: color-muted)
          [TU Dresden, Fakultät Umweltwissenschaften, Institut für Kartographie, 2025]
        },
      )[
        #set text(lang: "de")
        #set par(first-line-indent: (amount: 0.55cm, all: false))
        #heading(level: 1, numbering: none, outlined: true)[Zusammenfassung (Deutsch)]
        #set heading(numbering: none, outlined: false)
        #summary-de
      ]
    }

    // =========================================================================
    // 6. MAIN BODY + REFERENCES + APPENDIX
    // =========================================================================
    if print-mode { pagebreak(to: "odd") }
    in-body.update(true)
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
      [#strong[Publisher DOI:]], [#link("https://doi.org/" + doi)[#("https://doi.org/" + doi)]],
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
