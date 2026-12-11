# Qyber thesis class and template

> SPDX-FileCopyrightText: 2026 Frank Langbein <frank@langbein.org>\
> SPDX-License-Identifier: LPPL-1.3c

The **qthesis** class is a LaTeX class for research degree theses, plus ready-to-use templates. It provides a clean layout (A4, 12pt, 1.5 spacing), optional sans (default), serif, or hacker fonts, numeric or author--year citations, and a compact chapter style. The main thesis template suggests a common PhD structure (Introduction, Literature Review, Methods, Results, Discussion, optional Further Analysis, Conclusions and Future Work); chapters and sections can be adapted to the candidate's needs. The template in this directory demonstrates all features and can be filled with your own content.

For shorter documents related to the PhD (such as annual progress reports), the **qreport** class and the `progress-report.tex` example in this directory provide an article-style layout with a compact title block and suggested section structure. The report template is generic and can be adapted to match your institution's specific progress-review guidance.

## Getting started as a PhD student

This directory is intended to be your main PhD thesis and progress-report project, kept under version control in a git repository (for example a fork on GitHub, GitLab, or your institution's Git service).

- **Fork the template**: on your hosting platform (GitHub, GitLab, etc.), fork the upstream repository that contains this directory into your own namespace. Then clone *your fork* to your machine, so your local copy and remote stay linked.
- **Build once**: in this directory, run `make` (or `make ENGINE=pdf` / `make ENGINE=xe`) to build `main.pdf` and check that your toolchain is working.
- **Edit the thesis**:
  - Put global metadata in `main.tex` using `\title`, `\author`, `\degree`, `\university`, `\date`, and optionally `\keywords`.
  - Write your main chapters in `C1/chapter1.tex` through `C7/chapter7.tex` (add or remove chapter files as needed).
  - Use the appendix files in `AA/` and `AB/` (or create new ones) for supplementary material.

If you start from an upstream template repository, your fork will keep a relationship to that source. While you are still close to the original template, you can occasionally bring in upstream changes (for example by creating a merge request from the upstream project into your fork, or by adding an `upstream` remote and merging from it). Once you have made substantial local edits to the thesis template files, you should only merge upstream changes when strictly necessary and review all differences carefully; at that stage it is often simpler to treat your fork as independent and carry across only specific changes you really need.

## Progress reports with qreport

For progress reports and similar shorter documents:

- Use `progress-report.tex` as a starting point. It demonstrates the `qreport` class, report metadata (`\candidate`, `\programme`, `\supervisors`, `\reporttype`, `\reportperiod`, etc.), and a suggested section structure for typical PhD progress reviews.
- For each new report, create a copy of `progress-report.tex` with a descriptive name, for example:
  - `progress-report-year1.tex`
  - `progress-report-midterm.tex`
  - `progress-report-YYYY-MM.tex`
- To build a single report PDF, run:

  ```bash
  make progress-report.pdf         # or make <name>.pdf for another report file
  ```

- The `Makefile` also supports a `REPORTS` list. For example:

  ```bash
  REPORTS="progress-report-year1 progress-report-year2" make reports
  ```

  will build all configured report PDFs in one go.

Keep all your reports in this same repository so that they are versioned together with the thesis (and can be reviewed via normal git workflows instead of separate Overleaf projects).

## Build

The Makefile uses **latexmk** to run the LaTeX engine, bibliography, and cross-references as needed.

- **Build the thesis:** `make` or `make all` (produces `main.pdf`).
- **Remove build artifacts:** `make clean`. Use `make distclean` to also remove `main.pdf`, the report PDFs and `fonts/`.
- **Word count:** `make wordcount` for per-file and total word count (caption words shown separately).

**Choose the LaTeX engine** with the `ENGINE` variable (default: `lua` = lualatex):

- `make` or `make ENGINE=lua` -- LuaLaTeX
- `make ENGINE=pdf` -- pdfLaTeX
- `make ENGINE=xe` -- XeLaTeX

## Cardiff University requirements

The defaults follow Cardiff University's Policy on the Submission and
Presentation of Research Degree Theses (version 8.0, 08.05.2025): sans
serif text at 12pt, left-aligned, 1.5 line spacing (6.1, 6.2);
footnotes, captions and references at 11pt (6.3); roman numbers for the
preliminary pages, then arabic from 1, and a page number on every page
except the title page (6.4). The policy sets no margins; the thesis may be
printed double-sided and bound (2.9, 13.7), so the sides keep 3cm.

## Requirements

You need **latexmk**, **lualatex** (or pdflatex/xelatex if you switch engine), **makeglossaries** (for acronyms), and **bibtex** (for the bibliography). Install them via your distribution (TeX Live, MiKTeX, etc.).

## Fonts and obfuscation

- Every style and engine uses one set of families: Source Serif 4, Source Sans 3 and Inconsolata zi4 for roman, sans and typewriter; the style (**sans**, **serif**, **hacker**) chooses the body font. Mathematics takes its digits, operator names and alphabets from them (newtxmath letters under serif, newtxsf sans letters otherwise). Figures are proportional in text and tabular in tables, contents lists and formulas. Under LuaLaTeX and XeLaTeX the text uses the OpenType versions through `fontspec`, so a document looks the same whichever engine builds it.
- Layout: A4, 3cm side margins, 2cm at top and bottom; the running head and page number sit in the top margin. Captions read "**Figure 1.1.** Text"; references use `plainnat` with either citation style, DOIs linked to doi.org.
- XeLaTeX: keep `qtex-text.tec` (compiled from `qtex-text.map`) next to the class. With it, TeX ligatures (`--`, ``` `` ```, ...) work and an ASCII `"` stays a straight quotation mark, as under pdfLaTeX and LuaLaTeX; without it, `"` becomes a closing quote.
- Language: the class loads none. The templates load `\usepackage[british]{babel}` (with `latin` for the lipsum placeholder text in `main.tex`); change or remove it there.
- Class option **`obfuscate`** (qthesis and qreport) enables font obfuscation for any font (sans, serif, or hacker). Requires **LuaLaTeX**; with XeLaTeX or pdfLaTeX a warning is emitted and normal fonts are used.
- Generate obfuscated fonts with the build script. Default **`make hacker-font`** produces `fonts/hacker-obfuscated.otf` and `fonts/obfuscate-perm.lua` (use optional **`SEED=n`** for a reproducible permutation).
- To use obfuscation with **sans** or **serif**, run the script with the same **`--seed`** (e.g. same `SEED=` when using make), **`--font`** path to the base font (e.g. Source Sans 3 or Source Serif 4), and **`--output-font sans-obfuscated.otf`** or **`serif-obfuscated.otf`**. Example: `python3 scripts/build-hacker-font.py --output-dir fonts --seed 42 --font /path/to/SourceSans3-Regular.otf --output-font sans-obfuscated.otf`.
- For full obfuscation (including **\textbf**, **\textit**, and **\textsc** used in the class), generate all variants per family with the **same seed**: Regular, Bold, Italic, BoldItalic (e.g. `sans-obfuscated.otf`, `sans-obfuscated-Bold.otf`, `sans-obfuscated-Italic.otf`, `sans-obfuscated-BoldItalic.otf`). Optionally SmallCaps (used in newthought, headers, chapter titles) or Slanted if your font provides them. Expected files: `fonts/<base>.otf`, `fonts/<base>-Bold.otf`, `fonts/<base>-Italic.otf`, `fonts/<base>-BoldItalic.otf`, and `fonts/obfuscate-perm.lua` (shared).
- The obfuscated fonts cover Latin-1, Latin Extended-A and -B, combining accents, general punctuation (dashes, curly quotes, daggers, ellipsis), currency and letterlike symbols and the f-ligatures; any other character is missing from them. Fonts built by an older `build-hacker-font.py` cover Latin-1 only and still work; rebuild them for the rest.

## Quality checks

Run `make check` to run REUSE lint (license and copyright compliance; see [REUSE](https://reuse.software)). This project is REUSE-compliant (SPDX headers in source files, `LICENSES/LPPL-1.3c.txt`, `REUSE.toml` for `bibliography.bib` and the compiled `qtex-text.tec`, which cannot hold SPDX headers). If the `reuse` tool is not installed, the target reports that. You can extend the Makefile `check` target with thesis-specific checks (e.g. validating numbers against data sources, or scripts that regenerate tables from data and ensure the document is in sync).

`make test` (`scripts/test.py`) builds the templates with pdfLaTeX, LuaLaTeX
and XeLaTeX, again with a serif, two-sided, justified layout, and with LuaLaTeX
obfuscated. It fails on any error, warning, overfull or underfull box, fallback
font, repeated page label or differing page count between the engines, on a
page other than the title page without its number (Cardiff policy 6.4; not
checked when obfuscated, as the digits do not extract), and on readable
obfuscated text. `make test-quick` skips the variants; `make test-options`
adds a pdfLaTeX build of each template for each class option on its own. The build is in
`build/test`, which is ignored.

## Working with git (recommended over Overleaf)

We recommend keeping this project in a git repository hosted on a service such as GitHub, GitLab, or your institution's Git platform, instead of editing the sources directly on Overleaf. A simple workflow looks like this:

- **Edit, build, commit**:
  - Make changes to your `.tex` files (thesis or progress reports).
  - Run `make` (or `make reports`) to check that everything still compiles.
  - Use `git status` to see what changed, then `git commit` with a short message.
- **Use branches for bigger changes**: create a branch (e.g. `year2-results` or `rewrite-intro`) for substantial edits, and merge it back once you are happy.
- **Sync with a remote**: push regularly to your remote repository so your work is backed up and can be reviewed, commented on, or cloned to another machine.

If you migrate existing Overleaf content, copy your `.tex` and `.bib` files into this structure and commit them here; subsequent work can then proceed entirely in this git-based project.

## Where to put the class

The template expects `qthesis.cls` (and `qreport.cls` for the reports) in the same directory as `main.tex`, with `qthesis-licenses.tex` (the licence texts `\license` prints in full) and, for XeLaTeX, `qtex-text.tec`. To use the class in other projects, copy these files into that project or install them in your TEXMF tree.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to contribute (GitHub PRs, patches, or GitLab MRs if you have qyber.black access).

If you are using this repository as your own PhD thesis project and notice ways to improve the templates or documentation (for example clearer comments, additional example chapters or report sections, or better defaults), you are encouraged to feed those improvements back upstream:

- Open an issue on the upstream project describing the problem or suggestion.
- Or, from your fork, create a pull/merge request with a focused change (for example, a clearer explanation in `README.md`, an additional example in `progress-report.tex`, or a small class option that is generally useful).

Keep your own thesis- and report-specific customisations in your fork; only propose changes that are broadly useful to other students or supervisors.

## License and copyright

Template and class: **LPPL-1.3c**, Copyright (C) 2026 Frank Langbein \<<frank@langbein.org>\>. The Current Maintainer of this work is Frank Langbein [frank@langbein.org](mailto:frank@langbein.org). See the [LaTeX Project Public License](https://www.latex-project.org/lppl/). The `LICENSE` file in this directory contains the short notice.

## Reviewer comments (`%ID`)

To leave comments for a co-author or reviewer, use a line starting with `%ID` (e.g. `%F` for Frank), with a space after the ID. Place the comment on the line immediately after the sentence or element it refers to. Find all such comments with:

```bash
grep -r '^%[A-Za-z] ' *.tex */*.tex
```

When a comment is addressed, delete it. See the comment block at the top of `main.tex` for the full convention.
