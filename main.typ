// main.typ — Entry point for the cumulative habilitation thesis

#import "template.typ": habil-thesis

#let commit-sha = sys.inputs.at("commit", default: "")
#let build-date = sys.inputs.at("build_date", default: "December 2026")

#show: habil-thesis.with(
  title: [Geovisualizing Collective Perception: \ Integrating Opportunistic Data into the \ Planning Information Cycle],
  author: "Alexander Dunkel",
  author-with-title: "Dr.-Ing. Alexander Dunkel",
  birth-info: "geboren am 28.02.1984 in Forst (L.).",
  faculty: "Fakultät Umweltwissenschaften",
  university: "Technischen Universität Dresden",
  subject: "Geovisual Analytics",
  submission-date: "17 December 2025",
  defense-date: "15 October 2026",
  publication-date: build-date,
  urn: "urn:nbn:de:bsz:14-qucosa2-XXXXXX (to be assigned by SLUB Qucosa)",
  repo-gitlab: "https://gitlab.hrz.tu-chemnitz.de/ioer/FB-T/2026-12-14_habil_veroeffentlichung_ad", // ggf. anpassen
  repo-github: "https://github.com/Sieboldianus/habilitation-thesis", // ggf. anpassen
  commit-sha: commit-sha,
  logo: image(
    "assets/tud_logo.png", // idealerweise auf assets/tud_logo.svg umstellen
    width: 5.5cm,
    alt: "Logo of Technische Universität Dresden",
  ),
  dedication: [In memory of Hanne-L. Schmidt],
  abstract: include "chapters/abstract.typ",
  summary-de: include "chapters/summary_de.typ",
  print-mode: false,
)

#include "chapters/01_introduction.typ"
#include "chapters/02_foundations.typ"
#include "chapters/03_methods.typ"
#include "chapters/04_analytical_approach.typ"
#include "chapters/05_communication.typ"
#include "chapters/06_synthesis.typ"

#pagebreak()
#bibliography(
  "references.bib",
  title: [References],
  style: "styles/thesis.csl",
)

#pagebreak()
#include "appendix/publications.typ"
