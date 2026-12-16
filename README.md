# Geovisualizing Collective Perception: Integrating Opportunistic Data into the Planning Information Cycle

Public source repository for the cumulative habilitation thesis (*Habilitationsschrift*) by **Dr.-Ing. Alexander Dunkel**, Faculty of Environmental Sciences, Technische Universität Dresden (submitted Dec 17, 2025; defended Oct 15, 2026).

This repository implements a transparent, reproducible typesetting workflow that compiles an accessible, archival monograph (**PDF/A-2b** & **PDF/UA-1**) via GitLab CI/CD and automatically validates compliance with `veraPDF`.

- **Archival PDF (Qucosa):** *URN pending (deposit at SLUB Dresden / `tud.qucosa.de`)*
- **Primary Source (GitLab):** [ioer/FB-T/2026-12-14_habil_veroeffentlichung_ad](https://gitlab.hrz.tu-chemnitz.de/ioer/FB-T/2026-12-14_habil_veroeffentlichung_ad)
- **Public Mirror (GitHub):** [Sieboldianus/habilitation-thesis](https://github.com/Sieboldianus/habilitation-thesis)

## Structure

- `main.typ` & `template.typ` — document metadata, layout engine, colophon, and placeholder macros
- `chapters/` — English synopsis chapters (`01`–`06`), `abstract.typ`, and `summary_de.typ`
- `appendix/publications.typ` — structured bibliographic placeholders with active DOIs and data/code links for Papers I–VII
- `references.bib` & `styles/thesis.csl` — bibliography and minimal author-date CSL style
- `assets/` — vector graphics (`.svg`) and map figure (`.png`)
- `.gitlab-ci.yml` — builds and validates the PDF using the IOER FDZ container `typesetting-pdf-typst`

## Build & Validate Locally

Requires Docker (using the public IOER FDZ [typesetting-pdf-typst](https://gitlab.hrz.tu-chemnitz.de/ioer/fdz/tools/typesetting-pdf-typst) container) or a local Typst `>= 0.15` installation with `Linux Libertine O` and `Source Sans 3`:

```bash
# Compile PDF/A-2b & PDF/UA-1
docker run --rm -v "$(pwd):/work" -w /work \
  gcr.hrz.tu-chemnitz.de/ioer/fdz/tools/typesetting-pdf-typst:1.0.0 \
  typst compile --pdf-standard 1.7,a-2b,ua-1 main.typ Dunkel_2026_Geovisualizing_Collective_Perception.pdf

# Validate archival & accessibility standards
docker run --rm -v "$(pwd):/work" -w /work \
  gcr.hrz.tu-chemnitz.de/ioer/fdz/tools/typesetting-pdf-typst:1.0.0 \
  sh -c "verapdf --flavour 2b Dunkel_2026_Geovisualizing_Collective_Perception.pdf && verapdf --flavour ua1 Dunkel_2026_Geovisualizing_Collective_Perception.pdf"
```

## License

- **Thesis text & original figures (Figures 1, 2, 4):** [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) © 2026 Alexander Dunkel.
- **Exceptions:** Figure 3 is reproduced with permission from Eugen Ulmer KG (© Eugen Ulmer KG; see figure caption and `appendix/publications.typ` for DOI and source link). External articles referenced in the Appendix remain subject to their respective publishers' licenses.
- **Typst templates, scripts & CI/CD configuration:** [MIT License](LICENSE-CODE).
