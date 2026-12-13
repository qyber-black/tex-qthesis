
% qthesis.cls -- Qyber thesis class
% Engines: pdfLaTeX, XeLaTeX, LuaLaTeX.
% Layout: A4, 12pt, 3cm margins; 1.5 line spacing (default); raggedright (default) or justified;
%   main text 12pt, footnotes and captions at least 11pt. Prefer parenthetical asides;
%   use footnotes only sparingly (e.g. translations, optional clarifications).
% Chapter style: number/letter and title on first line; header has a top bar
%   and "Chapter N" or "Appendix A" label.
%
% SPDX-FileCopyrightText: 2026 Frank Langbein <frank@langbein.org>
% SPDX-License-Identifier: LPPL-1.3c
% This file may be distributed and/or modified under the terms of the
% LaTeX Project Public License (LPPL), version 1.3c.
% The latest version of this license is at https://www.latex-project.org/lppl/
% This work has the LPPL maintenance status `maintained'.
% The Current Maintainer of this work is Frank Langbein <frank@langbein.org>.
% This work consists of this file and the template files in the same distribution.
%
% User commands (set in preamble): \title, \author, \degree, \university, \date;
%   \license{SPDX-ID}, \copyrightholder{}, \licenseyear{} (optional).
% In document: \maketitle{abstract text}; \dedication{text} (optional); \bib{basename} for bibliography.
% Override acronym file: \renewcommand{\qthesisacronymfile}{yourfile.tex}.

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{qthesis}[2026/12/11 Qyber thesis class]

\makeatletter

% ------------------------------------------------------------------------------
% Class options
% ------------------------------------------------------------------------------
% Font: sans (default), serif, or hacker (typewriter/monospace throughout).
% Layout: oneside (default) or twoside for double-sided printing.
% Citation: numeric (default) [1], [1,2] or harvard (Author, 2000).
% Alignment: raggedright (default) = ragged-right; justified = fully justified text.
\newif\ifqthesis@justify
\qthesis@justifyfalse
\DeclareOption{raggedright}{\qthesis@justifyfalse}
\DeclareOption{justified}{\qthesis@justifytrue}

\newif\ifqthesis@font@sans
\newif\ifqthesis@font@serif
\newif\ifqthesis@font@hacker
\newif\ifqthesis@twoside
\newif\ifqthesis@cite@harvard

\qthesis@font@sanstrue
\qthesis@font@seriffalse
\qthesis@font@hackerfalse
\qthesis@twosidefalse
\qthesis@cite@harvardfalse

\DeclareOption{sans}{%
  \qthesis@font@sanstrue
  \qthesis@font@seriffalse
  \qthesis@font@hackerfalse
}
\DeclareOption{serif}{%
  \qthesis@font@sansfalse
  \qthesis@font@seriftrue
  \qthesis@font@hackerfalse
}
\DeclareOption{hacker}{%
  \qthesis@font@sansfalse
  \qthesis@font@seriffalse
  \qthesis@font@hackertrue
}

\newif\ifqthesis@noobfuscate
\qthesis@noobfuscatetrue
\DeclareOption{noobfuscate}{\qthesis@noobfuscatetrue}
\DeclareOption{obfuscate}{\qthesis@noobfuscatefalse}

\DeclareOption{harvard}{\qthesis@cite@harvardtrue}
\DeclareOption{numeric}{\qthesis@cite@harvardfalse}

\DeclareOption{twoside}{%
  \PassOptionsToClass{twoside}{book}%
  \qthesis@twosidetrue
}
\DeclareOption{oneside}{%
  \PassOptionsToClass{oneside}{book}%
  \qthesis@twosidefalse
}

\newif\ifqthesis@onehalfspacing
\newif\ifqthesis@linespread
\qthesis@onehalfspacingtrue
\qthesis@linespreadfalse
\DeclareOption{single}{\qthesis@onehalfspacingfalse\qthesis@linespreadfalse}
\DeclareOption{onehalfspacing}{\qthesis@onehalfspacingtrue\qthesis@linespreadfalse}
\DeclareOption{linespread115}{\qthesis@onehalfspacingfalse\qthesis@linespreadtrue\def\qthesis@linespreadval{1.15}}
\DeclareOption{linespread12}{\qthesis@onehalfspacingfalse\qthesis@linespreadtrue\def\qthesis@linespreadval{1.2}}

% Paragraph style: parskip (default) = vertical space between paragraphs; parindent = traditional first-line indent
\newif\ifqthesis@parindent
\qthesis@parindentfalse
\DeclareOption{parskip}{\qthesis@parindentfalse}
\DeclareOption{parindent}{\qthesis@parindenttrue}

% fullwidth = enable fullwidth environment and fullwidthfigure/fullwidthtable (extend into margin)
\newif\ifqthesis@fullwidth
\qthesis@fullwidthfalse
\DeclareOption{fullwidth}{\qthesis@fullwidthtrue}

% italic = chapter, section, subsection and captions in italic (default: bold/roman)
\newif\ifqthesis@italic
\qthesis@italicfalse
\DeclareOption{italic}{\qthesis@italictrue}

\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}
% One-sided by default (book itself defaults to twoside); an explicit
% twoside option still wins, as book processes it after oneside.
\PassOptionsToClass{oneside}{book}

\ProcessOptions\relax
\LoadClass[12pt,a4paper]{book}

% Use roman numerals (i, ii, ...) for front matter from the very first page,
% and treat the document as front matter until \mainmatter is called.
% In front matter: sections unnumbered (secnumdepth -1), only chapters in TOC (tocdepth 0).
% Close LOF/LOT/LOA write streams after .aux was read so \listoffigures etc.\ can read the files.
\AtBeginDocument{%
  \@ifundefined{qthesis@opened@lof}{}{\immediate\closeout\tf@lof}%
  \@ifundefined{qthesis@opened@lot}{}{\immediate\closeout\tf@lot}%
  \@ifundefined{qthesis@opened@loa}{}{\immediate\closeout\tf@loa}%
  % Release the streams: at \end{document} LaTeX writes list entries to any
  % defined \tf@lof etc., and a closed one goes to the terminal and log.
  \global\let\tf@lof\relax
  \global\let\tf@lot\relax
  \global\let\tf@loa\relax
  \@mainmatterfalse
  \pagenumbering{roman}%
  \setcounter{secnumdepth}{-1}%
  \setcounter{tocdepth}{0}%
}
% Avoid a leading empty page: the first \frontmatter (the class already
% starts in front matter) must not \cleardoublepage, which ships any
% material at \begin{document} (e.g. glossary writes) as a page.
\newif\ifqthesis@firstfrontmatter
\qthesis@firstfrontmattertrue
\let\qthesis@orig@frontmatter\frontmatter
\renewcommand{\frontmatter}{%
  \ifqthesis@firstfrontmatter
    \global\qthesis@firstfrontmatterfalse
    \@mainmatterfalse
  \else
    \qthesis@orig@frontmatter
  \fi
}
% Restore section numbering and TOC depth in main matter (no etoolbox here).
\let\qthesis@orig@mainmatter\mainmatter
\renewcommand{\mainmatter}{%
  \setcounter{secnumdepth}{3}%
  \setcounter{tocdepth}{3}%
  \addtocontents{toc}{\protect\setcounter{tocdepth}{3}}%
  \qthesis@orig@mainmatter
}

% ------------------------------------------------------------------------------
% Packages (required for class behaviour and layout)
% ------------------------------------------------------------------------------
\RequirePackage{iftex}
\ifPDFTeX
  % LY1 as well, for the one glyph T1 lacks that text uses: the ellipsis
  % (see \textellipsis below). T1, loaded last, stays the default.
  \RequirePackage[LY1,T1]{fontenc}%
  \RequirePackage[utf8]{inputenc}%
  \RequirePackage{lmodern}% Latin Modern as default font when using pdfTeX
\fi

\RequirePackage{fix-cm}% Allow CM to scale to arbitrary sizes if used

% A4 with 3cm at the sides and 2cm at top and bottom. Cardiff University's
% Policy on the Submission and Presentation of Research Degree Theses
% (version 8.0, 08.05.2025) sets no margins, but a thesis an examiner asks
% for on paper is printed double-sided and bound like a hardback (2.9,
% 13.7), so either side edge can be the bound one: 3cm leaves room for the
% binding. The running head sits in the top margin and the foot is empty.
% The head height is set with the page styles below; heightrounded makes
% the text height a whole number of lines.
\RequirePackage[a4paper,hmargin=3cm,top=2cm,bottom=2cm,headsep=24pt,heightrounded]{geometry}

% ------------------------------------------------------------------------------
% Float placement: relaxed so floats sit closer to first reference and full
% float pages are easier. Defaults are conservative (few floats per page, large
% text fraction), which can push figures/tables far away. We allow more floats per
% page and more of a page to be float area so the algorithm places them sooner.
% ------------------------------------------------------------------------------
\renewcommand{\topfraction}{0.9}        % max fraction of page for top floats (default 0.7)
\renewcommand{\bottomfraction}{0.7}     % max fraction for bottom floats (default 0.3)
% At least a tenth of a page with top or bottom floats is text (LaTeX:
% 0.2): at 0.05 the text room, about two lines, could not hold a heading
% with the two lines kept with it, and the page overflowed.
\renewcommand{\textfraction}{0.1}
\renewcommand{\floatpagefraction}{0.8}  % min fraction for a float-only page (default 0.5)
% A page of floats alone starts at the top, with the floats the usual
% \floatsep apart, instead of LaTeX's default of centring them vertically
% and spreading them over the page.
\setlength{\@fptop}{0pt}
\setlength{\@fpsep}{\floatsep}
\setlength{\@fpbot}{0pt plus 1fil}
\setlength{\@dblfptop}{0pt}
\setlength{\@dblfpsep}{\dblfloatsep}
\setlength{\@dblfpbot}{0pt plus 1fil}
\setcounter{topnumber}{4}               % max floats at top of page (default 2)
\setcounter{bottomnumber}{3}            % max floats at bottom (default 1)
\setcounter{totalnumber}{6}             % max total floats on a text page (default 3)
% Many floats waiting at once (a run of [p] figures, say) need more than
% LaTeX's 100 output cycles without a page and its 52 float slots.
\maxdeadcycles=1000
\@ifundefined{extrafloats}{}{\extrafloats{100}}
% One word space after a sentence, as in modern typesetting. It also makes
% every engine break lines alike: the extra space after a full stop
% (\fontdimen7) is 0.4pt in the Type1 Source fonts and 0.8pt in the
% OpenType ones.
\frenchspacing
% Float spacing: LaTeX's at 12pt is 12pt between floats, 20pt between a
% float and the text at the top or bottom of a page, and 14pt around an
% in-text float. The last two are reduced; with no skip below a bottom
% caption (see \belowcaptionskip) they still separate float and text.
\setlength{\floatsep}{12pt plus 2pt minus 2pt}
\setlength{\textfloatsep}{16pt plus 2pt minus 4pt}
\setlength{\intextsep}{12pt plus 2pt minus 2pt}
\setlength{\dblfloatsep}{\floatsep}
\setlength{\dbltextfloatsep}{\textfloatsep}

\RequirePackage{graphicx}% \includegraphics for figures
% ragged2e before amsmath: ragged2e replaces \@arrayparboxrestore and warns
% that "Command \@arrayparboxrestore has changed" if amsmath has already
% extended it; loaded first, amsmath extends ragged2e's version instead.
\ifqthesis@justify
  % Table cells, parboxes and minipages ragged right even in justified
  % text: their narrow measure leaves justified lines very loose.
  \RequirePackage[raggedrightboxes]{ragged2e}% justified body; package still available for \RaggedRight locally
\else
  \RequirePackage[document]{ragged2e}% \RaggedRight for left-aligned (ragged-right) paragraphs
\fi
\RequirePackage{amsmath,amsfonts,amssymb}% Standard math
\RequirePackage[dvipsnames,svgnames]{xcolor}% Link/cite colours (DarkBlue, DarkGreen)
\RequirePackage[tracking]{microtype}% Protrusion, expansion; tracking enables \textls for letterspacing (e.g. \newthought)
\RequirePackage{setspace}% \onehalfspacing
\RequirePackage{etoolbox}% \pretocmd, \patchcmd, \ifstrempty, etc.
\ifqthesis@fullwidth
  \IfFileExists{changepage.sty}{%
    \RequirePackage[strict]{changepage}%
  }{%
    \IfFileExists{chngpage.sty}{%
      \RequirePackage[strict]{chngpage}%
    }{%
      \PackageWarning{qthesis}{fullwidth option requires changepage or chngpage; fullwidth disabled}%
      \qthesis@fullwidthfalse
    }%
  }%
\fi

% When the .aux file is read at \begin{document}, the kernel sets \@writefile to
% \@gobbletwo, so \@writefile{lof}{...} etc.\ are discarded and .lof/.lot/.loa
% are never created. Patch so we write those to the list files; then
% \listoffigures etc.\ can read them and the lists appear.
\newwrite\tf@lof
\newwrite\tf@lot
\newwrite\tf@loa
\long\def\qthesis@writelist#1#2{%
  \@ifundefined{qthesis@opened@#1}{%
    \immediate\openout\csname tf@#1\endcsname\jobname.#1
    \expandafter\gdef\csname qthesis@opened@#1\endcsname{}%
  }{}%
  \immediate\write\csname tf@#1\endcsname{\unexpanded{#2}}%
}
\def\qthesis@write@lof#1{\qthesis@writelist{lof}{#1}}
\def\qthesis@write@lot#1{\qthesis@writelist{lot}{#1}}
\def\qthesis@write@loa#1{\qthesis@writelist{loa}{#1}}
% Only lof/lot/loa get written to list files; toc and others are gobbled (kernel behaviour).
\long\def\qthesis@writefile#1#2{%
  \edef\qthesis@write@arg{#1}%
  \ifx\qthesis@write@arg\qthesis@lofstr
    \qthesis@write@lof{#2}%
  \else
    \ifx\qthesis@write@arg\qthesis@lotstr
      \qthesis@write@lot{#2}%
    \else
      \ifx\qthesis@write@arg\qthesis@loastr
        \qthesis@write@loa{#2}%
      \else
        \@gobbletwo{#1}{#2}%
      \fi
    \fi
  \fi
}
\def\qthesis@lofstr{lof}\def\qthesis@lotstr{lot}\def\qthesis@loastr{loa}
\patchcmd{\document}{\let\@writefile\@gobbletwo}{\let\@writefile\qthesis@writefile}{}{}

% Citations: natbib with options matching class (harvard or numeric)
\ifqthesis@cite@harvard
  \RequirePackage[authoryear,round,sort&compress,longnamesfirst]{natbib}%
  % Author-year style: (Author, 2000; Author & Coauthor, 2001)
  \bibpunct{(}{)}{;}{a}{,}{,}%
\else
  % Numeric, compressed: [1], [1,2], [1--3]
  \RequirePackage[numbers,sort&compress,square]{natbib}%
  \bibpunct{[}{]}{,}{n}{,}{,}%
\fi
% Between bibliography entries: natbib's default is the list item spacing,
% 10pt at 12pt, close to a blank line.
\setlength{\bibsep}{4pt plus 1pt minus 1pt}
\RequirePackage{xurl}% Allow line breaks in URLs
\RequirePackage{hyperref}% PDF links, bookmarks, and metadata
% breakurl is for DVI output only: with pdfTeX writing PDF, hyperref links
% already break across lines and breakurl only warns that it is not needed.
\ifPDFTeX
  \ifnum\pdfoutput<1
    \RequirePackage[hyphenbreaks]{breakurl}%
  \fi
\fi

% Glossaries: if you define acronyms with \newacronym, a List of Acronyms is
% included in the front matter. Default style: long-short (first use: ``long (short)'',
% later: short). Build (when acronyms are used): pdflatex, then makeglossaries
% (or makeindex), then pdflatex again.
\RequirePackage[acronym,nomain,toc]{glossaries}% nomain: we only use acronyms, not the main glossary
\setacronymstyle{long-short}% First use: full form (abbreviation); later: abbreviation only
\newif\ifqthesis@hasacronyms
\qthesis@hasacronymsfalse
\pretocmd{\newacronym}{\global\qthesis@hasacronymstrue}{}{}
% Acronym file: loaded automatically if it exists. Override with
% \renewcommand{\qthesisacronymfile}{yourfile.tex} in the preamble.
\newcommand{\qthesisacronymfile}{acronyms.tex}
% Read at the end of the preamble, so that a document can still change
% \qthesisacronymfile with \renewcommand after \documentclass.
\AtEndPreamble{%
  \IfFileExists{\qthesisacronymfile}{\input{\qthesisacronymfile}}{}%
  \ifqthesis@hasacronyms
    \makeglossaries
    % All acronyms go into the list. \glsaddall writes to the glossary file;
    % at \begin{document} those writes were material on an otherwise empty
    % page, which a page break before any text (\chapter, a title page)
    % shipped as an empty first page. On the first page they cost nothing.
    \IfFormatAtLeastTF{2020/10/01}%
      {\AddToHook{shipout/firstpage}{\glsaddall}}%
      {\AtBeginDocument{\glsaddall}}%
  \fi
}

% Redirect bare \cite to \citep and emit a warning, so authors use \citep
% (parenthetical) or \citet (narrative) explicitly.
\renewcommand{\cite}{%
  \PackageWarning{qthesis}{Use \string\citep\space or \string\citet\space instead of \string\cite}%
  \citep
}

% Caption labels set off from the text: "Figure 1." in bold (italic under
% the italic option), the text in the caption font, at least 11pt.
\RequirePackage[font=small,labelsep=period,labelfont=bf]{caption}
\setlength{\abovecaptionskip}{6pt}%
% 6pt between a caption and its figure or table (the caption package puts
% it on the correct side); none on the far side, where the float
% separation already applies.
\setlength{\belowcaptionskip}{0pt}%
\ifqthesis@italic
  \captionsetup{labelfont=it,textfont=it}%
\fi
\RequirePackage{textcomp}% \textcopyright for copyright page, \textdegree, etc.

% Epigraph: chapter- or section-opening quote. Usage: \epigraph{quote text}{source}
\newcommand{\epigraph}[2]{%
  \par\vspace{1.5\baselineskip}%
  \begin{flushright}%
  \small #1\par
  \vspace{0.5ex}%
  \textit{#2}%
  \end{flushright}%
  \vspace{\baselineskip}%
  \par
}

% Under LuaTeX and XeTeX, a fontspec family of the given font with the given
% features, its NFSS name stored in the macro (for the tabular figures below).
\ExplSyntaxOn
\cs_new_protected:Npn \qthesis@fontspecfamily #1#2#3
  { \fontspec_set_family:Nnn #1 {#3} {#2} }
\ExplSyntaxOff

% \qthesis@withlig\setmainfont{name}{features} runs
% \setmainfont{name}[<TeX ligatures>,features], and
% \qthesis@withligfam\macro{name}{features} runs \qthesis@fontspecfamily likewise,
% with the features expanded first: they may hold \qthesis@serifrenderer.
\def\qthesis@withlig#1#2#3{%
  \edef\qthesis@tmp{\noexpand#1{\unexpanded{#2}}[\qthesis@lig,#3]}\qthesis@tmp}
\def\qthesis@withligfam#1#2#3{%
  \edef\qthesis@tmp{\noexpand\qthesis@fontspecfamily\noexpand#1{\unexpanded{#2}}{\qthesis@lig,#3}}%
  \qthesis@tmp}
% TeX ligatures with a straight " (see the font configuration below).
\def\qthesis@textligatures{%
  \ifluatex
    \directlua{
      local everywhere = { ["*"] = { ["*"] = true } }
      fonts.handlers.otf.addfeature("qtlig", {
        { type = "substitution", features = everywhere, order = { "qtlig" },
          prepend = true, data = { [0x0027] = 0x2019, [0x0060] = 0x2018 } },
        { type = "ligature", features = everywhere, order = { "qtlig" },
          prepend = true, data = {
            [0x2013] = { 0x2D, 0x2D }, [0x2014] = { 0x2D, 0x2D, 0x2D },
            [0x201C] = { 0x60, 0x60 }, [0x201D] = { 0x27, 0x27 },
            [0x00A1] = { 0x21, 0x60 }, [0x00BF] = { 0x3F, 0x60 },
            [0x201E] = { 0x2C, 0x2C }, [0x00AB] = { 0x3C, 0x3C },
            [0x00BB] = { 0x3E, 0x3E } } },
      })
      local direct = node.direct
      local is_char, setchar = direct.is_char, direct.setchar
      local getnext, getdisc = direct.getnext, direct.getdisc
      local disc_t = node.id("disc")
      local trep = { [0x0027] = 0x2019, [0x0060] = 0x2018 }
      local tlig = {
        [0x2013] = { [0x002D] = { char = 0x2014 } },
        [0x002D] = { [0x002D] = { char = 0x2013 } },
        [0x0060] = { [0x0060] = { char = 0x201C } },
        [0x0027] = { [0x0027] = { char = 0x201D } },
        [0x0021] = { [0x0060] = { char = 0x00A1 } },
        [0x003F] = { [0x0060] = { char = 0x00BF } },
        [0x002C] = { [0x002C] = { char = 0x201E } },
        [0x003C] = { [0x003C] = { char = 0x00AB } },
        [0x003E] = { [0x003E] = { char = 0x00BB } } }
      local function proc(head, font)
        local n = head
        while n do
          local c, id = is_char(n, font)
          local rep = c and trep[c]
          if rep then setchar(n, rep)
          elseif id == disc_t then
            local pre, post, replace = getdisc(n)
            proc(pre, font) proc(post, font) proc(replace, font)
          end
          n = getnext(n)
        end
      end
      fonts.constructors.features.otf.register {
        name = "qtlig", default = false,
        description = "TeX ligatures, straight double quote",
        manipulators = { plug = function(tfmdata)
          local characters = tfmdata.characters
          for codepoint, ligatures in next, tlig do
            local char = characters[codepoint]
            if char then char.ligatures = ligatures end
          end
        end },
        processors = { position = 1, plug = proc },
      }
    }%
    \def\qthesis@lig{Ligatures=TeXOff,RawFeature=+qtlig}%
    % HarfBuzz mode needs luaotfload with luaharfbuzz (TeX Live 2020 on).
    \ifnum\directlua{tex.sprint(luaotfload and luaotfload.harfbuzz and 1 or 0)}=1
      \def\qthesis@serifrenderer{,Renderer=HarfBuzz}%
    \else
      \def\qthesis@serifrenderer{}%
      \PackageInfo{qthesis}{luaotfload has no HarfBuzz: Source Serif in node
        mode, without some kerning pairs after opening quotes}%
    \fi
  \else
    \def\qthesis@serifrenderer{}%
    \def\qthesis@lig{Ligatures=TeX}%
    % The mapping is in use if it turns `` into one glyph.
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \font\qthesis@maptest="[SourceSerif4-Regular.otf]:mapping=qtex-text" at 10pt
      \font\qthesis@maptestx="[SourceSerif4-Regular.otf]" at 10pt
      \setbox\z@\hbox{\qthesis@maptest ``}%
      \setbox\tw@\hbox{\qthesis@maptestx ``}%
      \ifdim\wd\z@<\wd\tw@
        \def\qthesis@lig{Mapping=qtex-text}%
      \else
        \PackageInfo{qtex}{Mapping qtex-text not found, so XeTeX sets "
          as a closing quote}%
      \fi
    }{}%
  \fi
}

% ------------------------------------------------------------------------------
% Font configuration (depends on class options: sans (default), serif, hacker)
% ------------------------------------------------------------------------------
% Every engine uses the same fonts: the pdfTeX packages below choose the
% OpenType versions through fontspec under LuaTeX and XeTeX, and newtxmath
% or newtxsf sets the mathematics, so fontspec is loaded with no-math.
% (fontspec used to load system fonts by name, "Source Sans Pro" and
% "Source Serif Pro"; Adobe renamed them Source Sans 3 and Source Serif 4,
% so the names were not found and the text fell back to TeX Gyre Heros or
% Termes, with Latin Modern Math.) Only obfuscation, which needs its own font files and is
% LuaLaTeX-only, still sets fonts with fontspec and unicode-math.
\newif\ifqthesis@obfuscating
\qthesis@obfuscatingfalse
\ifluatex \ifqthesis@noobfuscate \else \qthesis@obfuscatingtrue \fi \fi
\ifqthesis@obfuscating
  \RequirePackage{fontspec}%
  \defaultfontfeatures{Ligatures=TeX}%
  \IfFileExists{fonts/obfuscate-perm.lua}{%
    \directlua{%
      local perm = dofile("fonts/obfuscate-perm.lua")
      local PUA = 0xE000
      luatexbase.add_to_callback("luaotfload.patch_font", function(tfmdata)
        if not tfmdata or not tfmdata.characters then return end
        if not tfmdata.characters[PUA] then return end
        if tfmdata.characters[0x41] then return end
        tfmdata.embedding = "full"
        tfmdata.qthesis_obfuscated = true
        for c, off in pairs(perm) do
          local src = PUA + off
          if tfmdata.characters[src] then
            tfmdata.characters[c] = tfmdata.characters[src]
          end
        end
        for c, off in pairs(perm) do
          local slot = PUA + off
          if tfmdata.characters[slot] then
            tfmdata.characters[slot].unicode = slot
            tfmdata.characters[slot].tounicode = slot
          end
        end
      end, "qthesis_obfuscate_full_embed")
    }%
    \AtBeginDocument{%
      \directlua{%
        local perm = dofile("fonts/obfuscate-perm.lua")
        local PUA = 0xE000
        local hlist_id = node.id("hlist")
        local vlist_id = node.id("vlist")
        local function obfuscate_glyphs(head)
          for n in node.traverse(head) do
            if n.id == node.id("glyph") then
              local tfm = fonts.hashes.identifiers[n.font]
              if tfm and tfm.qthesis_obfuscated and perm[n.char] then
                n.char = PUA + perm[n.char]
              end
            elseif (n.id == hlist_id or n.id == vlist_id) and n.head then
              obfuscate_glyphs(n.head)
            end
          end
          return head
        end
        luatexbase.add_to_callback("pre_linebreak_filter", obfuscate_glyphs, "qthesis_obfuscate")
        luatexbase.add_to_callback("pre_output_filter", obfuscate_glyphs, "qthesis_obfuscate")
      }%
    }%
  }{%
    \PackageError{qthesis}{%
      Obfuscation requires fonts/obfuscate-perm.lua.\MessageBreak
      Generate it with the build script (see README).%
    }{%
      Then re-run LaTeX.%
    }%
  }%
  \ifqthesis@font@sans
    \IfFileExists{fonts/sans-obfuscated.otf}{%
      \def\qthesis@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/sans-obfuscated-Bold.otf}{\g@addto@macro\qthesis@obf@opts{,BoldFont=sans-obfuscated-Bold}}{}%
      \IfFileExists{fonts/sans-obfuscated-Italic.otf}{\g@addto@macro\qthesis@obf@opts{,ItalicFont=sans-obfuscated-Italic}}{}%
      \IfFileExists{fonts/sans-obfuscated-BoldItalic.otf}{\g@addto@macro\qthesis@obf@opts{,BoldItalicFont=sans-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/sans-obfuscated-SmallCaps.otf}{\g@addto@macro\qthesis@obf@opts{,SmallCapsFont=sans-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/sans-obfuscated-Slanted.otf}{\g@addto@macro\qthesis@obf@opts{,SlantedFont=sans-obfuscated-Slanted}}{}%
      \setmainfont{sans-obfuscated}[\qthesis@obf@opts]%
      \setsansfont{sans-obfuscated}[\qthesis@obf@opts]%
      \setmonofont{sans-obfuscated}[\qthesis@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qthesis}{%
        Obfuscation requires fonts/sans-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{%
        Then re-run LaTeX.%
      }%
    }%
  \fi
  \ifqthesis@font@serif
    \IfFileExists{fonts/serif-obfuscated.otf}{%
      \def\qthesis@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/serif-obfuscated-Bold.otf}{\g@addto@macro\qthesis@obf@opts{,BoldFont=serif-obfuscated-Bold}}{}%
      \IfFileExists{fonts/serif-obfuscated-Italic.otf}{\g@addto@macro\qthesis@obf@opts{,ItalicFont=serif-obfuscated-Italic}}{}%
      \IfFileExists{fonts/serif-obfuscated-BoldItalic.otf}{\g@addto@macro\qthesis@obf@opts{,BoldItalicFont=serif-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/serif-obfuscated-SmallCaps.otf}{\g@addto@macro\qthesis@obf@opts{,SmallCapsFont=serif-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/serif-obfuscated-Slanted.otf}{\g@addto@macro\qthesis@obf@opts{,SlantedFont=serif-obfuscated-Slanted}}{}%
      \setmainfont{serif-obfuscated}[\qthesis@obf@opts]%
      \setsansfont{serif-obfuscated}[\qthesis@obf@opts]%
      \setmonofont{serif-obfuscated}[\qthesis@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qthesis}{%
        Obfuscation requires fonts/serif-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{%
        Then re-run LaTeX.%
      }%
    }%
  \fi
  \ifqthesis@font@hacker
    \IfFileExists{fonts/hacker-obfuscated.otf}{%
      \def\qthesis@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/hacker-obfuscated-Bold.otf}{\g@addto@macro\qthesis@obf@opts{,BoldFont=hacker-obfuscated-Bold}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Italic.otf}{\g@addto@macro\qthesis@obf@opts{,ItalicFont=hacker-obfuscated-Italic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-BoldItalic.otf}{\g@addto@macro\qthesis@obf@opts{,BoldItalicFont=hacker-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-SmallCaps.otf}{\g@addto@macro\qthesis@obf@opts{,SmallCapsFont=hacker-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Slanted.otf}{\g@addto@macro\qthesis@obf@opts{,SlantedFont=hacker-obfuscated-Slanted}}{}%
      \setmainfont{hacker-obfuscated}[\qthesis@obf@opts]%
      \setsansfont{hacker-obfuscated}[\qthesis@obf@opts]%
      \setmonofont{hacker-obfuscated}[\qthesis@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qthesis}{%
        Obfuscation requires fonts/hacker-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{%
        Then re-run LaTeX.%
      }%
    }%
  \fi
  % At the end of the preamble, so that a document's own mathtools comes
  % first, as it must. Latin Modern Math has no bold weight: the bold
  % version (\boldmath, \boldsymbol) emboldens it.
  \AtEndPreamble{%
    \RequirePackage{unicode-math}%
    \setmathfont{Latin Modern Math}[Scale=MatchLowercase]%
    \setmathfont{Latin Modern Math}[Scale=MatchLowercase,version=bold,FakeBold=2]%
  }%
\else
  \ifqthesis@noobfuscate \else
    \PackageWarningNoLine{qthesis}{Obfuscation is LuaLaTeX-only; using normal fonts}%
  \fi
  % One set of families in every style and on every engine: Source Serif 4
  % (\rmdefault), Source Sans 3 (\sfdefault) and Inconsolata zi4
  % (\ttdefault); the style only chooses \familydefault. Loading all three
  % keeps \textrm, \textsf and \texttt off Latin Modern.
  \ifPDFTeX\else
    \RequirePackage[no-math]{fontspec}%
    \defaultfontfeatures{Ligatures=TeX}%
  \fi
  % sourcesans and sourceserif replace sourcesanspro and sourceserifpro,
  % which now only warn and load them; older TeX trees have only the old.
  \IfFileExists{sourceserif.sty}%
    {\RequirePackage{sourceserif}}%
    {\RequirePackage{sourceserifpro}}%
  % sourceserif sets \seriesdefault to regular, a series only the Source
  % fonts declare (as an alias of m); zi4, and the Latin Modern a beamer
  % body still has while sourcesans loads, have only m and b.
  \def\seriesdefault{m}\fontseries{m}%
  \IfFileExists{sourcesans.sty}%
    {\RequirePackage[proportional]{sourcesans}}%
    {\RequirePackage{sourcesanspro}}%
  % The inconsolata package is pdfTeX-only; TeX Live ships the same
  % Inconsolata zi4 as OpenType for fontspec. fontspec gives a mono font's
  % word space no stretch or shrink; WordSpace=1 keeps the font's own (the
  % same as pdfTeX's zi4: 3pt and 2pt at 12pt), which justified hacker text
  % needs and which keeps \code spacing the same on every engine.
  %
  % Under LuaTeX and XeTeX the three families are set here rather than by
  % the packages, for two reasons:
  % - TeX ligatures (-- --- `` '' and so on) as under pdfTeX, where " is
  %   the straight quotation mark: fontspec's Ligatures=TeX also turns it
  %   into a closing curly quote. LuaTeX uses the feature qtlig (luaotfload's
  %   tlig without that substitution), XeTeX the mapping qtex-text (TeX
  %   Live's tex-text without it) when it is found, Ligatures=TeX otherwise.
  % - Under LuaTeX, HarfBuzz shapes Source Serif, as under XeTeX: luaotfload's
  %   default node mode leaves out 59 of its kerning pairs after an opening
  %   quote. Source Sans stays in node mode, which kerns it fully; HarfBuzz
  %   there drops hyphenation points ("motiv-ation" for "mo-tiv-a-tion").
  \ifPDFTeX
    \RequirePackage{inconsolata}%
    % Inconsolata has no italic, slanted or small-caps shape: substitute upright,
    % without a font warning, as the fontspec setting below does under LuaTeX
    % and XeTeX.
    % The font definitions are read first, as shapes need a declared family.
    \def\qthesis@zifour#1#2{%
      \InputIfFileExists{#2zi4.fd}{}{}%
      \@ifundefined{#1+zi4}{}{%
        \DeclareFontShape{#1}{zi4}{m}{it}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sl}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{it}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sl}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sc}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sc}{<->ssub*zi4/b/n}{}}}%
    \qthesis@zifour{T1}{t1}\qthesis@zifour{OT1}{ot1}\qthesis@zifour{LY1}{ly1}%
  \else
    \qthesis@textligatures
    \defaultfontfeatures{}%
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \qthesis@withlig\setmainfont{SourceSerif4}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}\qthesis@serifrenderer}%
    }{}%
    \IfFontExistsTF{SourceSans3-Regular.otf}{%
      \qthesis@withlig\setsansfont{SourceSans3}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}}%
    }{}%
    \qthesis@withlig\setmonofont{Inconsolatazi4}{Extension=.otf,
      UprightFont=*-Regular,BoldFont=*-Bold,ItalicFont=*-Regular,
      BoldItalicFont=*-Bold,SlantedFont=*-Regular,BoldSlantedFont=*-Bold,
      SmallCapsFont=*-Regular,WordSpace=1}%
    % A document's own fontspec families keep fontspec's usual default.
    \defaultfontfeatures{Ligatures=TeX}%
  \fi
  \ifqthesis@font@sans \renewcommand{\familydefault}{\sfdefault}\fi
  \ifqthesis@font@serif \renewcommand{\familydefault}{\rmdefault}\fi
  \ifqthesis@font@hacker \renewcommand{\familydefault}{\ttdefault}\fi
  % Figures: proportional in running text, tabular (every digit one width)
  % where digits must align: tables, lists of contents and formulas. The
  % tabular families are the Type1 TLF versions under pdfTeX and fontspec
  % families of the same files with Numbers=Tabular otherwise.
  \edef\qthesis@prop@rm{\rmdefault}%
  \edef\qthesis@prop@sf{\sfdefault}%
  \let\qthesis@tab@rm\qthesis@prop@rm
  \let\qthesis@tab@sf\qthesis@prop@sf
  \ifPDFTeX
    \IfFileExists{T1SourceSerifFour-TLF.fd}{\def\qthesis@tab@rm{SourceSerifFour-TLF}}{}%
    \IfFileExists{T1SourceSansThree-TLF.fd}{\def\qthesis@tab@sf{SourceSansThree-TLF}}{}%
  \else
    \qthesis@withligfam\qthesis@tab@rm{SourceSerif4}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}\qthesis@serifrenderer}%
    \qthesis@withligfam\qthesis@tab@sf{SourceSans3}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}}%
  \fi
  % Mathematics: newtxmath with its serif italic letters under serif, and
  % newtxsf with sans italic letters and Greek under sans and hacker.
  \ifqthesis@font@serif
    \RequirePackage{newtxmath}%
  \else
    \IfFileExists{newtxsf.sty}%
      {\RequirePackage{newtxsf}}%
      {\RequirePackage{newtxmath}}%
  \fi
  % Digits, operator names (\sin, \log) and the alphabets \mathrm,
  % \mathbf, \mathit, \mathsf and \mathtt come from the text families,
  % so that a digit in a formula is the digit of the surrounding text.
  % They use the Type1 OT1 versions of the same fonts on every engine:
  % OT1 is the encoding newtxmath's accents and upright Greek expect, and
  % the fontspec families under LuaTeX and XeTeX exist in TU only.
  \IfFileExists{OT1SourceSansThree-TLF.fd}%
    {\def\qthesis@math@sf{SourceSansThree-TLF}}%
    {\def\qthesis@math@sf{SourceSansPro-TLF}}%
  \IfFileExists{OT1SourceSerifFour-TLF.fd}%
    {\def\qthesis@math@rm{SourceSerifFour-TLF}}%
    {\def\qthesis@math@rm{SourceSerifPro-LF}}%
  \def\qthesis@math@tt{zi4}%
  \ifqthesis@font@sans \let\qthesis@math@body\qthesis@math@sf \let\qthesis@math@it\qthesis@math@sf \fi
  \ifqthesis@font@serif \let\qthesis@math@body\qthesis@math@rm \let\qthesis@math@it\qthesis@math@rm \fi
  % Inconsolata has no italic: \mathit under hacker is Source Sans italic.
  \ifqthesis@font@hacker \let\qthesis@math@body\qthesis@math@tt \let\qthesis@math@it\qthesis@math@sf \fi
  \DeclareSymbolFont{operators}{OT1}{\qthesis@math@body}{m}{n}%
  \SetSymbolFont{operators}{bold}{OT1}{\qthesis@math@body}{b}{n}%
  \DeclareSymbolFontAlphabet{\mathrm}{operators}%
  \DeclareMathAlphabet{\mathbf}{OT1}{\qthesis@math@body}{b}{n}%
  \DeclareMathAlphabet{\mathit}{OT1}{\qthesis@math@it}{m}{it}%
  \SetMathAlphabet{\mathit}{bold}{OT1}{\qthesis@math@it}{b}{it}%
  \DeclareMathAlphabet{\mathsf}{OT1}{\qthesis@math@sf}{m}{n}%
  \SetMathAlphabet{\mathsf}{bold}{OT1}{\qthesis@math@sf}{b}{n}%
  \DeclareMathAlphabet{\mathtt}{OT1}{\qthesis@math@tt}{m}{n}%
  \SetMathAlphabet{\mathtt}{bold}{OT1}{\qthesis@math@tt}{b}{n}%
  % newtxmath defines \openbox (its end-of-proof square); amsthm defines the
  % same name with \newcommand and stops with "Command \openbox already
  % defined" in any document that loads it. Release the name for amsthm.
  \@ifundefined{openbox}{}{\let\openbox\relax}%
\fi

% Tabular figures: the roman and sans families become their tabular
% versions, and the current font follows if it is one of them (typewriter
% is tabular already). Local to the group it is used in.
\@ifundefined{qthesis@tab@sf}{\let\qthesis@tabularfigures\relax}{%
  \def\qthesis@tabularfigures{%
    \let\rmdefault\qthesis@tab@rm
    \let\sfdefault\qthesis@tab@sf
    \edef\qthesis@curfam{\f@family}%
    \ifx\qthesis@curfam\qthesis@prop@rm \fontfamily{\qthesis@tab@rm}\selectfont\fi
    \ifx\qthesis@curfam\qthesis@prop@sf \fontfamily{\qthesis@tab@sf}\selectfont\fi
  }%
}
\AtBeginEnvironment{tabular}{\qthesis@tabularfigures}
\AtBeginEnvironment{tabular*}{\qthesis@tabularfigures}
\AtBeginEnvironment{tabularx}{\qthesis@tabularfigures}
\AtBeginEnvironment{longtable}{\qthesis@tabularfigures}
\AtBeginEnvironment{tblr}{\qthesis@tabularfigures}
\AtBeginEnvironment{longtblr}{\qthesis@tabularfigures}
\AtBeginEnvironment{talltblr}{\qthesis@tabularfigures}
% (After \makeatletter: parskip later patches \@starttoc at "\begingroup \makeatletter".)
\patchcmd{\@starttoc}{\makeatletter}{\makeatletter\qthesis@tabularfigures}{}{}

% Small caps and emphasis under the hacker option: Inconsolata (zi4) has no
% small caps and no italic or slanted shape, so \scshape and \itshape fall
% back to upright with a font warning, and \emph is invisible. The class's
% own small caps use \qthesis@scshape, which is upright under hacker; emphasis
% is bold there.
\ifqthesis@font@hacker
  \let\qthesis@scshape\upshape
  \IfFormatAtLeastTF{2020/10/01}{\DeclareEmphSequence{\bfseries}}{}%
\else
  \let\qthesis@scshape\scshape
\fi

% Typewriter hyphenation. The typewriter fonts are declared with \hyphenchar
% -1, so a long \texttt word cannot break and runs into the margin. The
% selectfont hook enables hyphenation for whichever typewriter font is
% selected, at any size (kernel 2021-06 or later). Not under the hacker
% option, whose body font is typewriter.
\ifqthesis@font@hacker\else
  \def\qthesis@tthyphen{%
    \edef\qthesis@curfamily{\f@family}%
    \edef\qthesis@ttfamily{\ttdefault}%
    \ifx\qthesis@curfamily\qthesis@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qthesis@tthyphen}}{}%
\fi

% Under the hacker option the body font is typewriter, and with \hyphenchar
% -1 a line cannot break even at an explicit hyphen: a compound such as
% Attribution-NonCommercial-ShareAlike ran into the margin. The hyphen
% character is set for the typewriter fonts as above, so explicit hyphens
% break, and \hyphenpenalty 10000 still keeps words from being hyphenated.
\ifqthesis@font@hacker
  \def\qthesis@tthyphen{%
    \edef\qthesis@curfamily{\f@family}%
    \edef\qthesis@ttfamily{\ttdefault}%
    \ifx\qthesis@curfamily\qthesis@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qthesis@tthyphen}}{}%
  \hyphenpenalty=10000
\fi

% ------------------------------------------------------------------------------
% Layout defaults for the Qyber thesis class
% ------------------------------------------------------------------------------
\ifqthesis@onehalfspacing
  \onehalfspacing
\else
  \ifqthesis@linespread
    \linespread{\qthesis@linespreadval}%
  \else
    \singlespacing
  \fi
\fi
% ragged2e set its stretch (2em) when it loaded, in the font current then:
% Latin Modern, whose em at 12pt is 11.75pt as Type1 and 12pt as OpenType.
% Set in the body font, every engine gets the same.
\begingroup
  \normalfont
  \global\CenteringLeftskip\z@\@plus2em
  \global\RaggedLeftLeftskip\z@\@plus2em
  \global\CenteringRightskip\z@\@plus2em
  \global\RaggedRightRightskip\z@\@plus2em
\endgroup
\ifqthesis@justify\else \RaggedRight\fi
% Emergency stretch, the extra stretch of TeX's last pass, is 3em. In
% ragged-right text a larger value (20em was tried) makes very short lines
% almost free, so TeX ended lines early before long identifiers rather than
% break them where \code allows; 3em breaks them and still lets a line end
% before an unbreakable \verb.
\emergencystretch=3em
% Tolerance 1000 rather than 200: a line may end well short (ragged right)
% or be loosely spaced (justified) where the alternative is a line running
% into the margin, as before a long formula or identifier; such lines stay
% expensive, so ordinary paragraphs break as before.
\tolerance=1000
% Pages end where their text ends; two-sided documents would otherwise
% stretch the space on every page to the same height (\flushbottom).
\raggedbottom

% Tight list style: smaller margins and label separation
\setlength{\leftmargini}{1pc}
\setlength{\leftmarginii}{1pc}
\setlength{\leftmarginiii}{1pc}
\setlength{\leftmarginiv}{1pc}
\setlength{\leftmarginv}{1pc}
\setlength{\leftmarginvi}{1pc}
\setlength{\labelsep}{0.5pc}
\setlength{\labelwidth}{\leftmargini}
\addtolength{\labelwidth}{-\labelsep}

% Quote environments: smaller type and indents
\renewenvironment{verse}
 {\let\\\@centercr
  \list{}{\itemsep \z@
  \itemindent -1pc%
  \listparindent\itemindent
  \rightmargin \leftmargin
  \advance\leftmargin 1pc}%
  \small%
  \item\relax}
 {\endlist}
\renewenvironment{quotation}
 {\list{}{\listparindent 1pc%
  \itemindent \listparindent
  \rightmargin \leftmargin
  \parsep \z@ \@plus\p@}%
  \small%
  \item\relax\noindent\ignorespaces}
 {\endlist}
\renewenvironment{quote}
 {\list{}{\rightmargin\leftmargin}%
  \small%
  \item\relax}
 {\endlist}

% Paragraph style: parskip (default) or parindent
\ifqthesis@parindent
  \setlength{\parindent}{1em}%
  \setlength{\parskip}{0pt}%
  % Not through \RaggedRightParindent: ragged2e applies \RaggedRight in every
  % parbox, minipage and float, so every caption line would be indented and
  % overrun. Set the body indent after ragged2e's \begin{document} hook,
  % which sets \parindent to \RaggedRightParindent (0).
  \AtBeginDocument{\setlength{\parindent}{1em}}%
\else
  \RequirePackage{parskip}%
  % parskip puts a full paragraph gap (\parsep = \parskip) between list
  % items. Items are \itemsep + \parsep apart, so a negative \itemsep of
  % half the gap sets items a quarter line apart while paragraphs within an
  % item keep the full gap.
  \def\@listI{\leftmargin\leftmargini
    \topsep\z@ \parsep\parskip \itemsep-.5\parskip}%
  \let\@listi\@listI
  \@listi
  \def\@listii{\leftmargin\leftmarginii
    \labelwidth\leftmarginii\advance\labelwidth-\labelsep
    \topsep\z@ \parsep\parskip \itemsep-.5\parskip}%
  \def\@listiii{\leftmargin\leftmarginiii
    \labelwidth\leftmarginiii\advance\labelwidth-\labelsep
    \topsep\z@ \parsep\parskip \itemsep-.5\parskip}%
\fi

% ------------------------------------------------------------------------------
% Full-width content (when option fullwidth is set): fullwidth env and
% fullwidthfigure/fullwidthtable floats (extend into margin via adjustwidth).
% ------------------------------------------------------------------------------
% The overhang each side. Settable by the document through
% \setfullwidthoverhang; the page has 3cm side margins, so the default
% 2cm leaves 1cm to the paper edge. The overhang in force is clamped where
% it is used: full-width content keeps at least \qthesis@fullwidth@edge to the
% paper edge on every side margin (both pages of a two-sided layout), and a
% larger request is reduced, with one warning.
\newlength{\qthesis@fullwidth@overhang}
\setlength{\qthesis@fullwidth@overhang}{2cm}
\newcommand{\setfullwidthoverhang}[1]{%
  \setlength{\qthesis@fullwidth@overhang}{#1}%
}
\newlength{\qthesis@fullwidth@edge}
\setlength{\qthesis@fullwidth@edge}{3mm}
\newlength{\qthesis@fullwidth@use}
\newlength{\qthesis@fullwidth@room}
\newif\ifqthesis@fullwidth@warned
\newcommand{\qthesis@fullwidth@limit}[1]{%
  \setlength{\qthesis@fullwidth@room}{\dimexpr #1-\qthesis@fullwidth@edge\relax}%
  \ifdim\qthesis@fullwidth@room<\z@ \setlength{\qthesis@fullwidth@room}{\z@}\fi
  \ifdim\qthesis@fullwidth@room<\qthesis@fullwidth@use
    \ifqthesis@fullwidth@warned\else
      \ClassWarningNoLine{qthesis}{Full-width overhang \the\qthesis@fullwidth@overhang\space
        reduced to \the\qthesis@fullwidth@room, to keep \the\qthesis@fullwidth@edge\space
        to the paper edge}%
      \global\qthesis@fullwidth@warnedtrue
    \fi
    \setlength{\qthesis@fullwidth@use}{\qthesis@fullwidth@room}%
  \fi
}
\newcommand{\qthesis@fullwidth@clamp}{%
  \setlength{\qthesis@fullwidth@use}{\qthesis@fullwidth@overhang}%
  \qthesis@fullwidth@limit{\dimexpr 1in+\hoffset+\oddsidemargin\relax}%
  \qthesis@fullwidth@limit{\dimexpr\paperwidth-1in-\hoffset-\oddsidemargin-\textwidth\relax}%
  \if@twoside
    \qthesis@fullwidth@limit{\dimexpr 1in+\hoffset+\evensidemargin\relax}%
    \qthesis@fullwidth@limit{\dimexpr\paperwidth-1in-\hoffset-\evensidemargin-\textwidth\relax}%
  \fi
}
\ifqthesis@fullwidth
  \RequirePackage{varwidth}
  % A full-width float's caption takes the width of its content, not of the
  % widened float: the body is first set at its natural width with captions,
  % labels, notes and counter steps switched off, and the caption width is
  % that width, but never less than \textwidth, as in an ordinary float. The
  % body is read as an argument, so it cannot contain verbatim material.
  \newsavebox{\qthesis@fullwidth@box}
  \newlength{\qthesis@fullwidth@capwidth}
  \newcommand{\qthesis@fullwidth@nocaption}[2][]{}
  \newcommand{\qthesis@fullwidth@measure}[1]{%
    \begingroup
      \renewcommand{\caption}{\@ifstar\qthesis@fullwidth@nocaption\qthesis@fullwidth@nocaption}%
      \let\label\@gobble
      \renewcommand{\footnote}[2][]{}%
      \renewcommand{\footnotemark}[1][]{}%
      \let\index\@gobble
      \let\stepcounter\@gobble
      \let\refstepcounter\@gobble
      \let\addcontentsline\@gobblethree
      \sbox{\qthesis@fullwidth@box}{\begin{varwidth}{\linewidth}#1\end{varwidth}}%
      \global\qthesis@fullwidth@capwidth=\wd\qthesis@fullwidth@box
    \endgroup
    \ifdim\qthesis@fullwidth@capwidth<\textwidth
      \setlength{\qthesis@fullwidth@capwidth}{\textwidth}%
    \fi
  }
  \newenvironment{fullwidth}{%
    \qthesis@fullwidth@clamp
    \begin{adjustwidth}{-\qthesis@fullwidth@use}{-\qthesis@fullwidth@use}%
  }{%
    \end{adjustwidth}%
  }
  \NewDocumentEnvironment{fullwidthfigure}{O{htbp} +b}{%
    \begin{figure}[#1]%
    \qthesis@fullwidth@clamp
    \begin{adjustwidth}{-\qthesis@fullwidth@use}{-\qthesis@fullwidth@use}%
    \centering
    \qthesis@fullwidth@measure{#2}%
    \captionsetup{width=\qthesis@fullwidth@capwidth}%
    #2%
    \end{adjustwidth}%
    \end{figure}%
  }{}
  \NewDocumentEnvironment{fullwidthtable}{O{htbp} +b}{%
    \begin{table}[#1]%
    \qthesis@fullwidth@clamp
    \begin{adjustwidth}{-\qthesis@fullwidth@use}{-\qthesis@fullwidth@use}%
    \centering
    \qthesis@fullwidth@measure{#2}%
    \captionsetup{width=\qthesis@fullwidth@capwidth}%
    #2%
    \end{adjustwidth}%
    \end{table}%
  }{}
\else
  % Without the option -- or when changepage is unavailable, which
  % disables it above -- these must still exist, or a document that uses
  % them stops with "Environment fullwidthtable undefined" rather than
  % simply losing the overhang. Degrade to ordinary floats.
  \newenvironment{fullwidth}{\begingroup}{\endgroup}
  \newenvironment{fullwidthfigure}[1][htbp]{%
    \begin{figure}[#1]%
    \centering
  }{%
    \end{figure}%
  }
  \newenvironment{fullwidthtable}[1][htbp]{%
    \begin{table}[#1]%
    \centering
  }{%
    \end{table}%
  }
\fi

% ------------------------------------------------------------------------------
% \newthought and letterspacing
% ------------------------------------------------------------------------------
\newskip\qthesis@newthoughtskip
\setlength{\qthesis@newthoughtskip}{1.0\baselineskip plus 0.5ex minus 0.2ex}
% The letterspaced phrase of \newthought sits in a box whose width is the
% same on every engine: its unspaced width plus 0.05em between characters.
% microtype letterspaces differently under pdfTeX, LuaTeX and XeTeX (up to
% 0.6pt a word), which changed how the rest of the paragraph broke.
\ExplSyntaxOn
\cs_new_protected:Npn \qthesis@lsbox #1
  {
    \hbox_set:Nn \l_tmpa_box { \qthesis@scshape #1 }
    \dim_set:Nn \l_tmpa_dim
      { \box_wd:N \l_tmpa_box + 0.05em * ( \str_count:n {#1} - 1 ) }
    \makebox [ \l_tmpa_dim ] [ l ] { \textls[50]{ \qthesis@scshape #1 } }
  }
\ExplSyntaxOff
\@ifundefined{textls}{%
\PackageWarning{qthesis}{textls (microtype) not available; small caps without letterspacing}%
\newcommand{\newthought}[1]{\par\vspace{\qthesis@newthoughtskip}\noindent\textsc{#1}}%
}{%
\newcommand{\newthought}[1]{\par\vspace{\qthesis@newthoughtskip}\noindent\qthesis@lsbox{#1}}%
}

% ------------------------------------------------------------------------------
% Section/subsection: compact spacing and [hang] (titlesec); optional italic
% ------------------------------------------------------------------------------
\RequirePackage{titlesec}%
\ifqthesis@italic
  \titleformat{\section}[hang]{\normalfont\Large\itshape\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\itshape\raggedright}{\thesubsection}{1em}{}%
\else
  \titleformat{\section}[hang]{\normalfont\Large\bfseries\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\bfseries\raggedright}{\thesubsection}{1em}{}%
\fi
\titlespacing*{\section}{0pt}{3.5ex plus 1ex minus .2ex}{2.3ex plus .2ex}%
\titlespacing*{\subsection}{0pt}{3.25ex plus 1ex minus .2ex}{1.5ex plus .2ex}%
% Front matter wrappers, defined after titlesec: titlesec warns "Non standard
% sectioning command" for commands redefined before it is loaded.
% A front-matter \section is unnumbered (secnumdepth -1) and so sets no
% anchor of its own; \phantomsection gives its bookmark one, instead of
% hyperref warning that it shares its chapter's anchor.
\let\qthesis@orig@section\section
\renewcommand{\section}{%
  \if@mainmatter\else\phantomsection\fi
  \qthesis@orig@section
}
% Discourage \subsection and below in front matter (warn if used).
\let\qthesis@orig@subsection\subsection
\renewcommand{\subsection}{%
  \if@mainmatter\else\ifqthesis@inappendix\else
    \PackageWarning{qthesis}{Do not use \string\subsection\space in front matter; use \string\section\space only}%
  \fi\fi
  \qthesis@orig@subsection
}
\let\qthesis@orig@subsubsection\subsubsection
\renewcommand{\subsubsection}{%
  \if@mainmatter\else\ifqthesis@inappendix\else
    \PackageWarning{qthesis}{Do not use \string\subsubsection\space in front matter; use \string\section\space only}%
  \fi\fi
  \qthesis@orig@subsubsection
}
% Compact display spacing. \normalsize resets the display skips, and it runs
% at \begin{document} and after every size change, so they are added to its
% internal definition (\normalsize<space>, the robust command's body).
\expandafter\g@addto@macro\csname normalsize\space\endcsname{%
  \abovedisplayskip 6\p@ \@plus2\p@ \@minus4\p@
  \belowdisplayskip 6\p@ \@plus2\p@ \@minus4\p@
}%
\normalsize

% With parindent, LaTeX already leaves the first paragraph after a heading
% unindented. (A patch adding \noindent to \@afterheading started an empty
% paragraph after every heading: extra space before a following heading or
% list, and a lost \nobreak.)

% Footnote rule: thin rule and spacing above footnotes
% Its height must net to zero (as LaTeX's does): the output routine does not
% budget for it, and extra height made pages with footnotes overfull.
\renewcommand{\footnoterule}{%
  \kern-3\p@
  \hrule width 0.4\columnwidth height 0.4pt
  \kern 2.6\p@
}

% At document start: ensure footnotes/captions stay at least 11pt (\small);
% if \license was set, load qthesis-licenses.tex for full license text in the
% License chapter (optional; copy from package into your project).
\AtBeginDocument{%
  % \small, used for footnotes, captions and the bibliography, is 10.95pt at
  % 12pt: under the 11 point (11bp, 11.04pt) a word processor means, which
  % thesis rules such as Cardiff's set as the minimum. Make it 11bp.
  \def\qthesis@smallsize{11.04}%
  \expandafter\patchcmd\csname small\space\endcsname{\@xipt}{\qthesis@smallsize}{}%
    {\ClassWarningNoLine{qthesis}{Could not set \string\small\space to 11bp}}%
  \renewcommand{\footnotesize}{\small}%
  \ifqthesis@license
    \InputIfFileExists{qthesis-licenses.tex}{}{}%
  \fi
}

\microtypesetup{final,protrusion=true,nopatch=footnote}%
% No automatic letterspacing of small caps: microtype letterspaces
% differently under each engine, which changed line breaks. \textls (the
% running heads, \newthought) still letterspaces.
\microtypesetup{tracking=false}%
% The ellipsis glyph under pdfTeX too (from the LY1 font of the same
% family), rather than three spaced full stops: the same width as under
% LuaTeX and XeTeX, which take it from the OpenType font.
\ifPDFTeX
  \DeclareTextCommand{\textellipsis}{T1}{{\fontencoding{LY1}\selectfont\char133}}
\fi
% Font expansion only serves justification. In ragged-right text it leaves
% lines a fraction of a point over the measure (overfull \hbox, 0.1-0.3pt,
% in most paragraphs), so it is enabled for justified text only.
%
% ragged2e fixes the interword space (\spaceskip) and gives the right margin
% 2em of stretch, so an "underfull" ragged line is only a shorter line, with
% no stretched spaces. Its badness reaches 10000 only for a line about 9em
% short, a quarter of the measure; \hbadness 9999 reports just those, and
% boxes with no stretch at all, rather than every line that ends early
% before a long word.
% The obfuscated fonts hold permuted glyphs and no accented letters:
% protrusion, set per character, would move the wrong shapes and warns for
% every accented letter in microtype's lists.
\ifqthesis@obfuscating \microtypesetup{protrusion=false}\fi
\ifqthesis@justify
  \ifXeTeX\else \microtypesetup{expansion=true}\fi
\else
  \microtypesetup{expansion=false}%
  \hbadness=9999
\fi

\hypersetup{
  unicode=true,
  breaklinks=true,
  colorlinks=true,
  linkcolor=DarkBlue,
  citecolor=DarkGreen,
  urlcolor=DarkBlue,
  filecolor=DarkBlue,
  menucolor=DarkBlue
}
% \href text in DarkBlue (urlcolor); \url text in DarkGreen through \UrlFont.
% \href is not redefined: a redefinition reads the URL as an ordinary
% argument, and # or % in it then fails.

\def\UrlFont{\ttfamily\color{DarkGreen}}%

% ------------------------------------------------------------------------------
% Page style (headers and footers)
% ------------------------------------------------------------------------------

\RequirePackage{fancyhdr}

% Thin rule on plain pages; thick rule on chapter opening pages (behind chapter label)
\newlength{\qthesis@headruleheight}
\newlength{\qthesis@headruleheight@thick}
\setlength{\qthesis@headruleheight}{0.4pt}
\setlength{\qthesis@headruleheight@thick}{3.2pt}

% The head height (it holds the chapter bar) through geometry, so that the
% text block keeps its margins.
\geometry{headheight=32pt}

% No header/footer or rules (e.g. title page, abstract)
\fancypagestyle{empty}{%
  \fancyhf{}%
  \renewcommand{\headrulewidth}{0pt}%
  \renewcommand{\footrulewidth}{0pt}%
}

% Running heads: mark (left) in small caps; page number (right). Twoside: mark inner, page outer.
% Plain: thin rule only (used on all non--chapter-start pages).
\fancypagestyle{plain}{%
  \fancyhf{}%
  \ifqthesis@twoside
    \fancyhead[LE,RO]{\thepage}%
    \fancyhead[LO,RE]{\textls[50]{\qthesis@scshape\leftmark}}%
  \else
    \fancyhead[L]{\textls[50]{\qthesis@scshape\leftmark}}%
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrulewidth}{\qthesis@headruleheight}%
}

% Chapter start pages that use plain header (front matter, starred chapters, non-appendix back matter):
% same header as plain but thick rule on right, no label text.
% Chapter opening pages carry only the page number above the rule: the
% chapter title is on the page. The bar (and the chapter label) hang below
% the rule in a box of no height, so the page number stands exactly where
% the running head stands on every other page.
\fancypagestyle{plainchapter}{%
  \fancyhf{}%
  \ifqthesis@twoside
    \fancyhead[LE,RO]{\thepage}%
  \else
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrule}{%
    \hrule\@height\qthesis@headruleheight\@width\headwidth
    \vskip-\qthesis@headruleheight
    \vbox to\z@{%
      \hbox to\headwidth{\hfill\vrule\@height\qthesis@headruleheight@thick\@width3em}%
      \vss}%
  }%
  \renewcommand{\headrulewidth}{0pt}%
}

% Chapter opening (main matter / appendix): mark (left), page number + "CHAPTER N" / "APPENDIX A" (right) with thick rule.
% Same small caps + letterspacing as plain running heads.
\fancypagestyle{chapter}{%
  \fancyhf{}%
  \ifqthesis@twoside
    \fancyhead[LE,RO]{\thepage}%
  \else
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrule}{%
    \hrule\@height\qthesis@headruleheight\@width\headwidth
    \vskip-\qthesis@headruleheight
    \vbox to\z@{%
      \normalfont
      \setbox\z@\hbox{\Large\textls[50]{\qthesis@scshape\ifqthesis@italic\else\bfseries\fi\ \MakeUppercase{\@chapapp}~\qthesis@chapterlabel}}%
      \hbox to\headwidth{\hfill\vrule\@height\qthesis@headruleheight@thick\@width\wd\z@}%
      \hbox to\headwidth{\hfill\Large\textls[50]{\qthesis@scshape\ifqthesis@italic\else\bfseries\fi \MakeUppercase{\@chapapp}~\qthesis@chapterlabel}}%
      \vss}%
  }%
  \renewcommand{\headrulewidth}{0pt}%
}

% Page number only, no rule: the copyright page and pages left blank so that
% a chapter starts on a right-hand page. Cardiff's policy (6.4) wants a page
% number on every page except the title page.
\fancypagestyle{pagenumber}{%
  \fancyhf{}%
  \ifqthesis@twoside
    \fancyhead[LE,RO]{\thepage}%
  \else
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrulewidth}{0pt}%
}
\renewcommand{\cleardoublepage}{%
  \clearpage
  \if@twoside\ifodd\c@page\else
    \hbox{}\thispagestyle{pagenumber}\newpage
    \if@twocolumn\hbox{}\newpage\fi
  \fi\fi
}

\pagestyle{plain}

% ------------------------------------------------------------------------------
% Chapter and appendix headings
% ------------------------------------------------------------------------------
% Main matter: "1 Title", "2 Title". Appendix: "A Title", "B Title".
% Front matter chapters (unnumbered) get no number. \qthesis@chapterlabel is
% what appears in the header (number or appendix letter).
\def\@makechapterhead#1{%
  \vspace*{\baselineskip}%
  {\noindent\Huge\raggedright\ifqthesis@italic\itshape\else\bfseries\fi
    \if@mainmatter
      \thechapter\quad
    \else
      \ifqthesis@inappendix
        \qthesis@chapterletter\quad
      \fi
    \fi
    #1\par}%
  \vspace{\baselineskip}%
  \ifqthesis@parindent \everypar{\noindent \everypar{}}\fi
}
\def\@makeschapterhead#1{%
  \vspace*{\baselineskip}%
  {\noindent\Huge\raggedright\ifqthesis@italic\itshape\else\bfseries\fi #1\par}%
  \vspace{\baselineskip}%
  \ifqthesis@parindent \everypar{\noindent \everypar{}}\fi
}

% First page of unstarred chapters: "chapter" style in main/appendix; "plainchapter" (thick bar, no text) in front matter.
% First page of starred chapters (Lists, Abstract, etc.): "plainchapter".
\newif\ifqthesis@inappendix
\qthesis@inappendixfalse
\newif\ifqthesis@numberedchapter
\newcommand{\qthesis@chapterletter}{}
\def\qthesis@chapterlabel{\ifqthesis@inappendix \qthesis@chapterletter \else \thechapter \fi}

% After \backmatter, chapters are appendices: numbering A, B, C and section numbers A.1, A.2, ...
\newcounter{qthesis@appendixtoc@flag}
\let\qthesis@orig@backmatter\backmatter
\renewcommand{\backmatter}{%
  \qthesis@orig@backmatter
  \global\qthesis@inappendixtrue
  \setcounter{chapter}{0}%
  \setcounter{section}{0}%
  \gdef\@chapapp{\appendixname}%
  \gdef\thechapter{\@Alph\c@chapter}%
  % Distinct link targets: otherwise appendix A reuses chapter.1, section.1.1
  % and so on, and links to the appendix land in chapter 1.
  \gdef\theHchapter{appendix.\@Alph\c@chapter}%
  \gdef\thesection{\thechapter.\@arabic\c@section}%
  \gdef\thesubsection{\thesection.\@arabic\c@subsection}%
  \gdef\thesubsubsection{\thesubsection.\@arabic\c@subsubsection}%
  \gdef\theparagraph{\thesubsubsection.\@arabic\c@paragraph}%
  \gdef\thesubparagraph{\theparagraph.\@arabic\c@subparagraph}%
  \setcounter{secnumdepth}{3}%
  \setcounter{qthesis@appendixtoc@flag}{0}%
}

\let\qthesis@orig@appendix\appendix
\renewcommand{\appendix}{%
  \qthesis@orig@appendix
  \global\qthesis@inappendixtrue
}

% On each (unstarred) chapter: use "chapter" style on first page in main matter or
% appendix; otherwise "plain". Only numbered chapters (main + appendix) get label in mark.
\pretocmd{\@chapter}{%
  \if@mainmatter
    \qthesis@numberedchaptertrue
    \thispagestyle{chapter}%
  \else
    \ifqthesis@inappendix
      \qthesis@numberedchaptertrue
      \refstepcounter{chapter}%
      \xdef\qthesis@chapterletter{\@Alph\c@chapter}%
      \global\advance\c@qthesis@appendixtoc@flag\@ne
      \thispagestyle{chapter}%
    \else
      \qthesis@numberedchapterfalse
      \thispagestyle{plainchapter}%
    \fi
  \fi
  \pagestyle{plain}%
}{}{}

% Starred chapters (Lists, Dedication, Acknowledgements, Bibliography, License, etc.): set mark and use plainchapter style.
% Patch at begin document so we run after packages that may redefine \@schapter.
% Prepend thispagestyle so TOC/LOF/LOT/glossary (all use \chapter*) get plainchapter; append mark and pagestyle.
% (\apptocmd cannot append code that uses the argument #1; it failed
% silently, so the running head kept the previous chapter.) Hook code is
% stored as given, so the parameter is a single #.
\AtBeginDocument{%
  \let\qthesis@orig@schapter\@schapter
  \def\@schapter#1{%
    \thispagestyle{plainchapter}%
    \qthesis@orig@schapter{#1}%
    \qthesis@numberedchapterfalse
    \chaptermark{#1}%
    \pagestyle{plain}%
  }%
}

% TOC/LOF/LOT use uppercase names (e.g. LIST OF FIGURES); set mark to title case so header small caps look correct.
% Table of contents: patch at class load (book's definition is usually not redefined).
\patchcmd{\tableofcontents}{\@starttoc{toc}}{\chaptermark{Contents}\thispagestyle{plainchapter}\@starttoc{toc}}{}{}
% Bibliography: set mark to title case (natbib uses \bibsection; plain book uses \thebibliography).
\AtBeginDocument{%
  \patchcmd{\bibsection}{\@mkboth{\MakeUppercase{\bibname}}{\MakeUppercase{\bibname}}}{\@mkboth{\bibname}{\bibname}}{}{}%
  \patchcmd{\thebibliography}{\@mkboth{\MakeUppercase\bibname}{\MakeUppercase\bibname}}{\@mkboth{\bibname}{\bibname}}{}{}%
}%
% LOF/LOT/LOA: run with \MakeUppercase disabled; ensure plainchapter on first page (patch before wrapping).
\AtBeginDocument{%
  \patchcmd{\listoffigures}{\chapter*{\listfigurename}}{\chapter*{\listfigurename}\thispagestyle{plainchapter}}{}{}%
  \patchcmd{\listoftables}{\chapter*{\listtablename}}{\chapter*{\listtablename}\thispagestyle{plainchapter}}{}{}%
  \let\qthesis@orig@listoffigures\listoffigures
  \renewcommand{\listoffigures}{%
    \let\qthesis@saved@MakeUppercase\MakeUppercase
    \let\MakeUppercase\@firstofone
    \qthesis@orig@listoffigures
    \let\MakeUppercase\qthesis@saved@MakeUppercase
  }%
  \let\qthesis@orig@listoftables\listoftables
  \renewcommand{\listoftables}{%
    \let\qthesis@saved@MakeUppercase\MakeUppercase
    \let\MakeUppercase\@firstofone
    \qthesis@orig@listoftables
    \let\MakeUppercase\qthesis@saved@MakeUppercase
  }%
  \@ifundefined{listofalgorithms}{}{%
    \let\qthesis@orig@listofalgorithms\listofalgorithms
    \renewcommand{\listofalgorithms}{%
      \let\qthesis@saved@MakeUppercase\MakeUppercase
      \let\MakeUppercase\@firstofone
      \qthesis@orig@listofalgorithms
      \let\MakeUppercase\qthesis@saved@MakeUppercase
    }%
  }%
}

% Standard book class omits \numberline for backmatter chapters, so appendix
% entries in the TOC would show no "A", "B". We wrap \addcontentsline and
% inject \numberline for appendix chapters so the TOC shows "A Title", "B Title".
\def\qthesis@toc@name{toc}%
\def\qthesis@level@chapter{chapter}%
\def\qthesis@wrap@addcontentsline{%
  \let\qthesis@orig@addcontentsline\addcontentsline
  \def\addcontentsline##1##2##3{%
    \edef\qthesis@toc@arg{##1}%
    \edef\qthesis@level@arg{##2}%
    \ifx\qthesis@toc@arg\qthesis@toc@name
      \ifx\qthesis@level@arg\qthesis@level@chapter
        \ifnum\c@qthesis@appendixtoc@flag>\z@
          \global\advance\c@qthesis@appendixtoc@flag\m@ne
          \qthesis@orig@addcontentsline{##1}{##2}{\protect\numberline{\thechapter}##3}%
        \else
          \qthesis@orig@addcontentsline{##1}{##2}{##3}%
        \fi
      \else
        \qthesis@orig@addcontentsline{##1}{##2}{##3}%
      \fi
    \else
      \qthesis@orig@addcontentsline{##1}{##2}{##3}%
    \fi
  }%
}
\AtBeginDocument{\qthesis@wrap@addcontentsline}

% Put the bibliography into the TOC as a chapter
\patchcmd{\thebibliography}{\bibsection}{\bibsection\addcontentsline{toc}{chapter}{\bibname}}{}{}

% Supply \leftmark for running heads.
% Numbered chapters (main matter + appendix): label + title (e.g. "1. Introduction", "A. Title").
% Unnumbered (starred) chapters: title only (Contents, Abstract, Bibliography, License, etc.).
\renewcommand{\chaptermark}[1]{%
  \ifqthesis@numberedchapter
    \markboth{\qthesis@chapterlabel. #1}{}%
  \else
    \markboth{#1}{}%
  \fi
}
\renewcommand{\sectionmark}[1]{%
  \if@mainmatter
    \markboth{\ifnum\c@secnumdepth>\z@\thesection\ \fi#1}{}%
  \else
    \ifqthesis@inappendix
      \markboth{\ifnum\c@secnumdepth>\z@\thesection\ \fi#1}{}%
    \fi
  \fi
}
\renewcommand{\subsectionmark}[1]{}

% ------------------------------------------------------------------------------
% Metadata and title page
% ------------------------------------------------------------------------------
% User commands store values in internal macros used by \maketitlepage and \bib

\newcommand{\qthesis@title}{}
\newcommand{\qthesis@author}{}
\newcommand{\qthesis@degree}{}
\newcommand{\qthesis@university}{Your University}
% The date format without a language package: "11 December 2026". With
% babel, \today (title pages included) follows the document language.
\newcommand{\qthesis@today}{\number\day\ \ifcase\month\or
  January\or February\or March\or April\or May\or June\or
  July\or August\or September\or October\or November\or December\fi
  \ \number\year}
\newcommand{\qthesis@date}{\today}
\let\today\qthesis@today

\renewcommand{\title}[1]{\gdef\qthesis@title{#1}}
\renewcommand{\author}[1]{\gdef\qthesis@author{#1}}
\newcommand{\degree}[1]{\gdef\qthesis@degree{#1}}
\newcommand{\university}[1]{\gdef\qthesis@university{#1}}
\renewcommand{\date}[1]{\gdef\qthesis@date{#1}}

% Optional: keywords (only shown when \keywords{...} was called with non-empty argument)
\gdef\qthesis@keywords{}%
\newif\ifqthesis@haskeywords
\qthesis@haskeywordsfalse
\newcommand{\keywords}[1]{%
  \gdef\qthesis@keywords{#1}%
  \ifstrempty{#1}{}{\qthesis@haskeywordstrue}%
}

% ------------------------------------------------------------------------------
% License and copyright (SPDX)
% ------------------------------------------------------------------------------
% \license{SPDX-ID} enables a copyright page after the abstract and a License
% chapter before the bibliography. Optional: \copyrightholder, \licenseyear.

\newif\ifqthesis@license
\qthesis@licensefalse
\gdef\qthesis@licenseid{}%
\gdef\qthesis@copyrightholder{}%
\gdef\qthesis@licenseyear{}%

\newcommand{\license}[1]{%
  \qthesis@licensetrue
  \gdef\qthesis@licenseid{#1}%
}
\newcommand{\copyrightholder}[1]{\gdef\qthesis@copyrightholder{#1}}
\newcommand{\licenseyear}[1]{\gdef\qthesis@licenseyear{#1}}

% Map SPDX identifier to {display name, URL}. Unknown IDs get generic spdx.org link.
\def\qthesis@setlicfrompair#1{\expandafter\qthesis@setlicfrompair@aux#1}
\def\qthesis@setlicfrompair@aux#1#2{\gdef\qthesis@lic@name{#1}\gdef\qthesis@lic@url{#2}}
\expandafter\def\csname qthesis@lic@MIT\endcsname{{MIT License}{https://spdx.org/licenses/MIT.html}}
\expandafter\def\csname qthesis@lic@Apache-2.0\endcsname{{Apache License 2.0}{https://www.apache.org/licenses/LICENSE-2.0}}
\expandafter\def\csname qthesis@lic@GPL-3.0-only\endcsname{{GNU GPL License v3.0 only}{https://spdx.org/licenses/GPL-3.0-only.html}}
\expandafter\def\csname qthesis@lic@GPL-3.0-or-later\endcsname{{GNU GPL License v3.0 or later}{https://spdx.org/licenses/GPL-3.0-or-later.html}}
\expandafter\def\csname qthesis@lic@AGPL-3.0-only\endcsname{{GNU AGPL License v3.0 only}{https://spdx.org/licenses/AGPL-3.0-only.html}}
\expandafter\def\csname qthesis@lic@AGPL-3.0-or-later\endcsname{{GNU AGPL License v3.0 or later}{https://spdx.org/licenses/AGPL-3.0-or-later.html}}
\expandafter\def\csname qthesis@lic@GFDL-1.3\endcsname{{GNU Free Documentation License 1.3}{https://www.gnu.org/licenses/fdl-1.3.html}}
\expandafter\def\csname qthesis@lic@CC-BY-4.0\endcsname{{Creative Commons Attribution License 4.0}{https://creativecommons.org/licenses/by/4.0/legalcode}}
\expandafter\def\csname qthesis@lic@CC-BY-SA-4.0\endcsname{{Creative Commons Attribution-ShareAlike License 4.0}{https://creativecommons.org/licenses/by-sa/4.0/legalcode}}
\expandafter\def\csname qthesis@lic@CC-BY-NC-4.0\endcsname{{Creative Commons Attribution-NonCommercial License 4.0}{https://creativecommons.org/licenses/by-nc/4.0/legalcode}}
\expandafter\def\csname qthesis@lic@CC-BY-NC-SA-4.0\endcsname{{Creative Commons Attribution-NonCommercial-ShareAlike License 4.0}{https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode}}
\expandafter\def\csname qthesis@lic@CC-BY-NC-ND-4.0\endcsname{{Creative Commons Attribution-NonCommercial-NoDerivatives License 4.0}{https://creativecommons.org/licenses/by-nc-nd/4.0/legalcode}}
\expandafter\def\csname qthesis@lic@CC-BY-ND-4.0\endcsname{{Creative Commons Attribution-NoDerivatives License 4.0}{https://creativecommons.org/licenses/by-nd/4.0/legalcode}}
\expandafter\def\csname qthesis@lic@CC0-1.0\endcsname{{CC0 1.0 Universal}{https://creativecommons.org/publicdomain/zero/1.0/legalcode}}
\expandafter\def\csname qthesis@lic@BSD-2-Clause\endcsname{{BSD 2-Clause ``Simplified'' License}{https://spdx.org/licenses/BSD-2-Clause.html}}
\expandafter\def\csname qthesis@lic@BSD-3-Clause\endcsname{{BSD 3-Clause ``New'' or ``Revised'' License}{https://spdx.org/licenses/BSD-3-Clause.html}}
\expandafter\def\csname qthesis@lic@LPPL-1.3c\endcsname{{LaTeX Project Public License 1.3c}{https://www.latex-project.org/lppl/lppl-1-3c.html}}

% Resolve current \qthesis@licenseid to display name and URL (from table above or generic)
\newcommand{\qthesis@resolvelicense}{%
  \edef\qthesis@lic@curid{\qthesis@licenseid}%
  \edef\qthesis@lic@cstest{qthesis@lic@\qthesis@lic@curid}%
  \expandafter\@ifundefined\expandafter{\qthesis@lic@cstest}{%
    \gdef\qthesis@lic@name{SPDX: \qthesis@licenseid}%
    \gdef\qthesis@lic@url{https://spdx.org/licenses/\qthesis@licenseid.html}%
  }{%
    \expandafter\qthesis@setlicfrompair\csname qthesis@lic@\qthesis@lic@curid\endcsname
  }%
}

% Copyright page: shown after the title page when \license{...} was set.
% It carries a page number: Cardiff's policy (6.4) wants one on every page
% except the title page.
\newcommand{\qthesis@copyrightpage}{%
  \clearpage
  \thispagestyle{pagenumber}%
  \qthesis@resolvelicense
  \vfill
  \begin{center}
    \ \vfill
    Copyright\ \textcopyright\ \ifdefempty{\qthesis@licenseyear}{\number\year}{\qthesis@licenseyear}\ %
    \ifdefempty{\qthesis@copyrightholder}{\qthesis@author}{\qthesis@copyrightholder}\par
    \vspace{1ex}
    % REUSE-IgnoreStart
    This work is licensed under the \qthesis@lic@name.\\{\ttfamily SPDX-License-Identifier: \qthesis@licenseid}\\
    % REUSE-IgnoreEnd
    Full text: \url{\qthesis@lic@url}
  \end{center}
  \cleardoublepage
}

\newcommand{\maketitlepage}{%
  \begin{titlepage}
    \thispagestyle{empty}% No page number on title page
    \begin{center}
      \vspace*{3ex}
      {\Huge\bfseries \qthesis@title\par}
      \vfill
      {\LARGE \qthesis@author\par}
      \vfill\vfill\vfill
      % Only show the degree sentence if a non-empty degree has been set
      \ifdefempty{\qthesis@degree}{}{%
        {\Large A thesis submitted for the degree of\par}
        {\Large\bfseries \qthesis@degree\par}%
        \vspace{4ex}%
      }%
      \vspace{8ex}
      {\Large \qthesis@university\par}
      \vspace{2ex}
      {\Large \qthesis@date\par}
    \end{center}
  \end{titlepage}%
  % One-sided, titlepage resets the page counter to 1 when it ends, so
  % the next page would be i again. Front matter counts on from the
  % title page (i); \mainmatter restarts at 1 in arabic.
  \setcounter{page}{2}%
}

% Dedication: \dedication{...} inserts an unnumbered dedication chapter at that point.
\newcommand{\dedication}[1]{%
  \chapter[Dedication]{}\chaptermark{Dedication}%
  \ \hfill\parbox{0.5\textwidth}{\begin{flushright}\slshape
  #1%
  \end{flushright}}\hspace{2.4em}%
}

% Full front-matter sequence: title page, optional copyright page, abstract,
% then \frontlists (TOC, List of Figures, List of Tables, List of Algorithms, List of Acronyms)
\renewcommand{\maketitle}[1]{%
  \maketitlepage
  \ifqthesis@license
    \qthesis@copyrightpage
  \else
    \cleardoublepage
  \fi
  \begingroup
    \chapter{Abstract}%
    %\qthesis@numberedchapterfalse%
    %\chaptermark{Abstract}%
    #1%
    \ifqthesis@haskeywords
      \par\vspace{1\baselineskip}\noindent\textbf{Keywords:}\ \qthesis@keywords\par
    \fi
  \endgroup
  \cleardoublepage
  \frontlists
}

% ------------------------------------------------------------------------------
% Front matter: TOC and optional lists of figures, tables, algorithms
% ------------------------------------------------------------------------------
% We scan .lof/.lot/.loa (populated when .aux was read via our \@writefile patch)
% and only output each list if it has at least one entry.

\newif\ifqthesis@haslof
\newif\ifqthesis@haslot
\newif\ifqthesis@hasloa

% Standard \contentsline is 3-arg; hyperref uses 4. Consume 3 and optionally gobble 4th.
\newcommand{\qthesis@checklof}{%
  \qthesis@hasloffalse
  \begingroup
    \makeatletter
    \let\addvspace\@gobble
    \def\contentsline##1##2##3{%
      \global\qthesis@hasloftrue
      \@ifnextchar\bgroup{\@gobble}{}%
    }%
    \IfFileExists{\jobname.lof}{\input{\jobname.lof}}{}%
  \endgroup
}
\newcommand{\qthesis@checklot}{%
  \qthesis@haslotfalse
  \begingroup
    \makeatletter
    \let\addvspace\@gobble
    \def\contentsline##1##2##3{%
      \global\qthesis@haslottrue
      \@ifnextchar\bgroup{\@gobble}{}%
    }%
    \IfFileExists{\jobname.lot}{\input{\jobname.lot}}{}%
  \endgroup
}
\newcommand{\qthesis@checkloa}{%
  \qthesis@hasloafalse
  \begingroup
    \makeatletter
    \let\addvspace\@gobble
    \def\contentsline##1##2##3{%
      \global\qthesis@hasloatrue
      \@ifnextchar\bgroup{\@gobble}{}%
    }%
    \IfFileExists{\jobname.loa}{\input{\jobname.loa}}{}%
  \endgroup
}

\newcommand{\frontlists}{%
  \tableofcontents
  \cleardoublepage
  \qthesis@checklof
  \ifqthesis@haslof
    % The contents entry comes before the list, so that it points at the
    % list's first page; \cleardoublepage puts the anchor on that page.
    \cleardoublepage\phantomsection
    \addcontentsline{toc}{chapter}{\listfigurename}%
    \listoffigures
    \cleardoublepage
  \fi
  \qthesis@checklot
  \ifqthesis@haslot
    % The contents entry comes before the list, so that it points at the
    % list's first page; \cleardoublepage puts the anchor on that page.
    \cleardoublepage\phantomsection
    \addcontentsline{toc}{chapter}{\listtablename}%
    \listoftables
    \cleardoublepage
  \fi
  \qthesis@checkloa
  \ifqthesis@hasloa
    % The contents entry comes before the list, so that it points at the
    % list's first page; \cleardoublepage puts the anchor on that page.
    \cleardoublepage\phantomsection
    \addcontentsline{toc}{chapter}{\@ifundefined{listalgorithmname}{List of Algorithms}{\listalgorithmname}}%
    \listofalgorithms
    \cleardoublepage
  \fi
  \ifqthesis@hasacronyms
    % Only print if the acronym index file exists in the current directory.
    % This avoids accidentally picking up an unrelated \jobname.acr from TeX search paths.
    \IfFileExists{./\jobname.acr}{%
      \printglossary[type=\acronymtype]%
      \cleardoublepage
    }{%
      \PackageWarning{qthesis}{Acronyms defined but ./\jobname.acr missing. Run makeglossaries (or make) to build the List of Acronyms. Skipping list.}%
    }%
  \fi
}

% ------------------------------------------------------------------------------
% Bibliography
% ------------------------------------------------------------------------------
% Title of the bibliography chapter (natbib uses \bibname in \bibsection).
\renewcommand{\bibname}{References}
% \bib{basename} sets bibliography style (harvard -> agsm, numeric -> plainnat),
% optionally prints the License chapter (with full text if qthesis-licenses.tex
% defined it for this SPDX ID), then \bibliography{basename}.
% DOIs from the bibliography style (plainnat prints \doi{...}) link to
% doi.org; the .bbl only provides \doi when it is undefined.
\providecommand{\doi}[1]{\href{https://doi.org/#1}{doi:\,\nolinkurl{#1}}}
\newcommand{\bib}[1]{%
  \ifqthesis@cite@harvard
    \bibliographystyle{plainnat}% author-year citations; same reference list (with DOIs) as numeric
  \else
    \bibliographystyle{plainnat}%
  \fi
  \ifqthesis@license
    \qthesis@resolvelicense
    \chapter*{License}\label{sec:license}%
    \qthesis@numberedchapterfalse
    \chaptermark{License}%
    \addcontentsline{toc}{chapter}{License}%
    % REUSE-IgnoreStart
    This work is licensed under the \qthesis@lic@name.\\{\ttfamily SPDX-License-Identifier: \qthesis@licenseid}\par
    % REUSE-IgnoreEnd
    \vspace{1ex}
    \edef\qthesis@lic@textcs{qthesis@licensetext@\qthesis@licenseid}%
    \expandafter\@ifundefined\expandafter{\qthesis@lic@textcs}{%
      The full license text is available at: \url{\qthesis@lic@url}\par
    }{%
      {\small\@nameuse{\qthesis@lic@textcs}\par}%
    }%
    \vspace{2\baselineskip}%
  \fi
  \bibliography{#1}%
}

\makeatother
