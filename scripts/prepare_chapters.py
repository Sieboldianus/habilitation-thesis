#!/usr/bin/env python3
"""Split Pandoc-exported raw_habil.typ into clean Typst chapters & migrate citations."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "raw_habil.typ"
OUT = ROOT / "chapters"
OUT.mkdir(exist_ok=True)

text = RAW.read_text(encoding="utf-8")

# 1. Clean Pandoc escapes & artifacts
text = text.replace(r"\'", "'").replace(r'\"', '"').replace(r"\/", "/")
text = text.replace(";", "")  # Pandoc trailing semicolons after #emph[...];
# Note: restore any real semicolons inside prose/citations carefully!
# Wait: instead of global ';', only strip ';' immediately after ']'!
text = RAW.read_text(encoding="utf-8")
text = text.replace(r"\'", "'").replace(r'\"', '"').replace(r"\/", "/")
text = re.sub(r"\];", "]", text)
text = re.sub(r"#emph\[([^\]]+)\]", r"_\1_", text)
text = re.sub(r"#strong\[([^\]]+)\]", r"*\1*", text)
text = re.sub(r"<_Toc\d+>", "", text)
text = text.replace("<RefSection>", "")

# Fix known typos from Word draft
text = text.replace("Dunkel at al. 2024", "Dunkel et al. 2024")
text = text.replace("Bender at al. 2021", "Bender et al. 2021")
text = text.replace("geovisual analysics", "geovisual analytics")

# Fix Pandoc quirk where 4.1 / 5.1 heading lost its marker or got merged
# Split sections cleanly
markers = [
    ("abstract", "Abstract\n"),
    ("toc", "Contents\n"),
    ("01_introduction", "1 Introduction\n"),
    ("02_foundations", "2 Conceptual foundations: Perception and reaction\n"),
    ("03_methods", "3 Methodological components: Privacy, scalability, and validation\n"),
    ("04_analytical_approach", "4 Analytical approach: Disentangling drivers of change\n"),
    ("05_communication", "5 Communication and reflection\n"),
    ("06_synthesis", "6 Synthesis and outlook\n"),
    ("references", "References\n"),
]

positions = {}
for name, marker in markers:
    idx = text.find(marker)
    if idx == -1:
        raise ValueError(f"Marker not found: {marker!r}")
    positions[name] = idx

def extract(start_key, end_key):
    s = positions[start_key] + len(dict(markers)[start_key])
    e = positions[end_key]
    return text[s:e].strip()

# Save abstract
(OUT / "abstract.typ").write_text(extract("abstract", "toc") + "\n", encoding="utf-8")

# Citation replacements (longest / most specific first)
CITATIONS = [
    # Parenthetical single & with page numbers
    (r"\(Dunkel 2015, p\. 178\)", "#cite(<dunkel2015>, supplement: [p. 178])"),
    (r"\(Dunkel 2015, p\. 179ff\)", "#cite(<dunkel2015>, supplement: [pp. 179ff.])"),
    (r"\(Dunkel 2015, Highlights\)", "#cite(<dunkel2015>, supplement: [Highlights])"),
    (r"\(Dunkel 2016, p\. 27\)", "#cite(<dunkel2016>, supplement: [p. 27])"),
    (r"\(Dunkel 2016, p\. 17\)", "#cite(<dunkel2016>, supplement: [p. 17])"),
    (r"\(Dunkel 2021, p\. 141\)", "#cite(<dunkel2021>, supplement: [p. 141])"),
    (r"\(Dunkel 2021, p\. 145\)", "#cite(<dunkel2021>, supplement: [p. 145])"),
    (r"\(Dunkel 2021, p\. 150\)", "#cite(<dunkel2021>, supplement: [p. 150])"),
    (r"\(Dunkel et al\. 2019, p\. 5\)", "#cite(<dunkel2019>, supplement: [p. 5])"),
    (r"\(Dunkel et al\. 2019, p\. 4\)", "#cite(<dunkel2019>, supplement: [p. 4])"),
    (r"\(Dunkel et al\. 2020, p\. 13\)", "#cite(<dunkel2020>, supplement: [p. 13])"),
    (r"\(Agarwal 2012, p\. 9\)", "#cite(<agarwal2012>, supplement: [p. 9])"),
    (r"\(cited in Bell 2001, p\. 38\)", "(cited in #cite(<bell2001>, form: \"prose\"), p. 38)"),
    (r"\(e\.g\., Goodchild 2007; Girardin et al\. 2008\)", "(e.g., @goodchild2007; @girardin2008)"),
    (r"\(Sunstein 2017; boyd & Crawford 2012\)", "(@sunstein2017; @boyd2012)"),
    (r"\(see Sunstein 2017\)", "(see @sunstein2017)"),
    (r"\(see Urry 2002\)", "(see @urry2002)"),
    (r"\(see Bojic et al\. 2015\)", "(see @bojic2015)"),
    (r"\(e\.g\. see Schetinger et al\. 2023\)", "(e.g., see @schetinger2023)"),
    (r"\(McPhearson et al\. 2016, 2022\)", "(@mcphearson2016; @mcphearson2022)"),
    (r"\(Dunkel 2015\)", "@dunkel2015"),
    (r"\(Dunkel 2016\)", "@dunkel2016"),
    (r"\(Dunkel et al\. 2019\)", "@dunkel2019"),
    (r"\(Dunkel et al\. 2020\)", "@dunkel2020"),
    (r"\(Dunkel et al\. 2023a\)", "@dunkel2023a"),
    (r"\(Dunkel et al\. 2023b\)", "@dunkel2023b"),
    (r"\(Dunkel & Burghardt 2024\)", "@dunkel2024change"),
    (r"\(Dunkel et al\. 2024\)", "@dunkel2024genai"),
    (r"\(Dunkel et al\. 2025b\)", "@dunkel2025b"),
    (r"\(Dunkel & Nieswand 2025\)", "@dunkel2025data"),
    (r"\(Deci & Ryan 2000\)", "@deci2000"),
    (r"\(Daniel 2001\)", "@daniel2001"),
    (r"\(boyd & Crawford 2012\)", "@boyd2012"),
    (r"\(Robinson 2017\)", "(#cite(<robinson2017>, form: \"prose\"))"),
    (r"\(Dror 2013\)", "@dror2013"),
    (r"\(Dror & Harnad 2008\)", "@dror2008"),
    (r"\(McPhearson et al\. 2022\)", "@mcphearson2022"),
    (r"\(Chalmers 1995\)", "@chalmers1995"),
    (r"\(Zhou et al\. 2025\)", "@zhou2025"),
    (r"\(Kaplan 1985\)", "@kaplan1985"),
    (r"\(Palmer & Hoffman 2001\)", "@palmer2001"),
    (r"\(Goodchild 2007\)", "@goodchild2007"),
    (r"\(Reyman 2013\)", "@reyman2013"),
    (r"\(Rapacciuolo et al\. 2021\)", "@rapacciuolo2021"),
    (r"\(Webb et al\. 1966\)", "@webb1966"),
    (r"\(Lynch 1960\)", "@lynch1960"),
    (r"\(Manson & O'Sullivan 2006\)", "@manson2006"),
    (r"\(Øian et al\. 2018\)", "@oian2018"),
    (r"\(Dwork et al\. 2010\)", "@dwork2010"),
    (r"\(Dwork 2010\)", "@dwork2010"),
    (r"\(Dwork & Mulligan 2013\)", "@dwork2013"),
    (r"\(Desfontaines et al\. 2019\)", "@desfontaines2019"),
    (r"\(Gruebner et al\. 2017\)", "@gruebner2017"),
    (r"\(Flajolet et al\. 2007\)", "@flajolet2007"),
    (r"\(Mannix et al\. 1995\)", "@mannix1995"),
    (r"\(Sampson et al\. 1997\)", "@sampson1997"),
    (r"\(Wolfram 2016\)", "@wolfram2016"),
    (r"\(Richter & Winter 2011\)", "@richter2011"),
    (r"\(Arias-Arévalo et al\. 2023\)", "@arias2023"),
    # Narrative / prose citations
    (r"Zube et al\. \(1982\)", "#cite(<zube1982>, form: \"prose\")"),
    (r"Tress & Tress \(2001\)", "#cite(<tress2001>, form: \"prose\")"),
    (r"David J\. Linden \(2021\)", "David J. #cite(<linden2021>, form: \"prose\")"),
    (r"Kevin Lynch \(1960\)", "Kevin #cite(<lynch1960>, form: \"prose\")"),
    (r"Thomas Nagel \(1974\)", "Thomas #cite(<nagel1974>, form: \"prose\")"),
    (r"Harvey \(2013\)", "#cite(<harvey2013>, form: \"prose\")"),
    (r"Stefanidis et al\. \(2013\)", "#cite(<stefanidis2013>, form: \"prose\")"),
    (r"Ghermandi & Sinclair \(2019\)", "#cite(<ghermandi2019>, form: \"prose\")"),
    (r"Sunstein \(2017\)", "#cite(<sunstein2017>, form: \"prose\")"),
    (r"Etzion and Niblett \(2010\)", "#cite(<etzion2010>, form: \"prose\")"),
    (r"Zimmermann et al\. \(1973\)", "#cite(<zimmermann1973>, form: \"prose\")"),
    (r"Dustdar & Rosenberg \(2007\)", "#cite(<dustdar2007>, form: \"prose\")"),
    (r"Dunkel et al\. \(2019\)", "#cite(<dunkel2019>, form: \"prose\")"),
    (r"Andrienko et al\. \(2019\)", "#cite(<andrienko2019>, form: \"prose\")"),
    (r"Wood et al\. 2013", "#cite(<wood2013>, form: \"prose\")"),
    (r"Ghermandi \(2018\)", "#cite(<ghermandi2018>, form: \"prose\")"),
    (r"Sinclair et al\. \(2018\)", "#cite(<sinclair2018>, form: \"prose\")"),
    (r"Dervin \(1983\)", "#cite(<dervin1983>, form: \"prose\")"),
    (r"Agarwal \(2012\)", "#cite(<agarwal2012>, form: \"prose\")"),
    (r"de Haan & Rotmans \(2011\)", "#cite(<dehaan2011>, form: \"prose\")"),
    (r"Arias-Arévalo et al\. \(2023\)", "#cite(<arias2023>, form: \"prose\")"),
    (r"Zipf \(1949\)", "#cite(<zipf1949>, form: \"prose\")"),
    (r"Richter and Winter \(2011\)", "#cite(<richter2011>, form: \"prose\")"),
    (r"Kazhamiakin et al\. \(2015\)", "#cite(<kazhamiakin2015>, form: \"prose\")"),
    (r"Latifi et al\. \(2022\)", "#cite(<latifi2022>, form: \"prose\")"),
    (r"Robinson \(2017\)", "#cite(<robinson2017>, form: \"prose\")"),
]

chapters = [
    ("01_introduction", "1 Introduction", "02_foundations"),
    ("02_foundations", "2 Conceptual foundations: Perception and reaction", "03_methods"),
    ("03_methods", "3 Methodological components: Privacy, scalability, and validation", "04_analytical_approach"),
    ("04_analytical_approach", "4 Analytical approach: Disentangling drivers of change", "05_communication"),
    ("05_communication", "5 Communication and reflection", "06_synthesis"),
    ("06_synthesis", "6 Synthesis and outlook", "references"),
]

# Also normalize headings inside body
for fname, title, nxt in chapters:
    body = extract(fname, nxt)
    # Strip leading "N " from title for Typst auto-numbering
    clean_title = re.sub(r"^\d+\s+", "", title)
    # Convert subheadings like "2.1 Some title" -> "== Some title"
    body = re.sub(r"^(\d+\.\d+)\s+(.+)$", r"== \2", body, flags=re.MULTILINE)
    # Replace numbered list "+" with Typst "+"
    # Replace Figures with clean Typst #figure(...) templates
    if fname == "01_introduction":
        body = re.sub(
            r'#box\(image\("media/image2\.png"[^)]+\)\)\s+\*Figure 1\.\*[^\n]+',
            '''#figure(
  image("../assets/fig1_cycle.svg", width: 85%, alt: "Diagram of the planning information cycle showing the feedback loop between society, social media communication services, privacy-preserving analytics services, and spatial decision makers."),
  caption: [The planning information cycle. This conceptual model illustrates the feedback loop between society and spatial decision-making, mediated by opportunistic data. The cycle moves from data generation (digital traces and VGI) through a privacy-preserving geovisual analytics system to inform planning decisions. These decisions, in turn, shape the physical environment and public discourse. (Source: Author, adapted from @dunkel2020).],
) <fig-cycle>''',
            body,
        )
        body = re.sub(
            r'#box\(image\("media/image3\.png"[^)]+\)\)\s+\*Figure 2\.\*[^\n]+',
            '''#figure(
  image("../assets/fig2_sets.svg", width: 92%, alt: "Diagram of the Social-Ecological-Technological Systems (SETS) model shown temporally as interacting gears on the left and spatially as three stacked layers (Technological, Social, Ecological) producing observed data on the right."),
  caption: [The SETS model as an analytical lens. This framework disentangles the coupled influences of social (human), ecological (environmental), and technological (platform) systems on opportunistic data. It serves as the critical filter for interpreting digital traces across time and space, distinguishing genuine social signals from technological artifacts. (Source: Author, adapted from @dunkel2024change).],
) <fig-sets>''',
            body,
        )
    elif fname == "05_communication":
        body = re.sub(
            r'#box\(image\("media/image4\.png"[^)]+\)\)\*Figure 3\.\*[^\n]+',
            '''#figure(
  image("../assets/fig3_traces.png", width: 92%, alt: "Map of Germany showing digital landscape traces from tourists (red) and locals (blue) based on geosocial media posts from 2007 to 2022, alongside protected areas and the Way of St. James."),
  caption: [Geosocial data patterns in Germany. A map showing digital landscape traces from tourists and locals for Germany based on historic worldwide data (Flickr, Instagram, Twitter/X, iNaturalist, 2007–2022). © Eugen Ulmer KG (_Naturschutz und Landschaftsplanung_, #cite(<dunkel2025a>, form: "prose"), #link("https://doi.org/10.1399/NuL.190572")[DOI: 10.1399/NuL.190572], #link("https://www.nul-online.de/themen/landschafts-und-umweltplanung/article-8287901-201982/digitale-spuren-in-der-landschaft-.html")[nul-online.de]), reproduced with permission. Corresponding data publication: @dunkel2025data (#link("https://doi.org/10.71830/VDMUWW")[DOI: 10.71830/VDMUWW]).],
) <fig-traces>''',
            body,
        )
    elif fname == "06_synthesis":
        body = re.sub(
            r'#box\(image\("media/image5\.png"[^)]+\)\)\*Figure 4\.\*[^\n]+',
            '''#figure(
  image("../assets/fig4_pipeline.svg", width: 100%, alt: "Architecture diagram of the Responsible Geosocial Data Pipeline from signals of collective perception through sourcing, harmonization, cryptographic pseudonymization, HyperLogLog abstraction, and FAIR dissemination to societal reflection."),
  caption: [The Responsible Geosocial Data Pipeline. The diagram illustrates the project's core framework, from responsible data acquisition and privacy-preserving processing to FAIR-compliant dissemination, all driven by a continuous governance cycle that incorporates changes of geosocial data sources, and responds to scientific and societal inquiry.],
) <fig-pipeline>''',
            body,
        )

    for pat, repl in CITATIONS:
        body = re.sub(pat, repl, body)

    # Check for any remaining "(Author 20xx)" patterns
    leftover = re.findall(r"\([^)]*\b(?:19|20)\d{2}[a-z]?\b[^)]*\)", body)
    if leftover:
        print(f"[{fname}] Remaining parenthetical years to check: {leftover}")

    content = f"= {clean_title}\n\n{body}\n"
    (OUT / f"{fname}.typ").write_text(content, encoding="utf-8")

print("Done! Chapters written to chapters/*.typ")
