% qreport.cls -- Qyber report class for PhD progress and related reports
% Standalone article-style class (no dependency on qarticle/qtex).
% Layout: A4, 12pt, single spacing by default; ragged-right; section-level
% structure only (no chapters). Title block at top of first page.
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
% User commands (set in preamble):
%   \title, \date;
%   \candidate, \studentid, \programme, \institution, \school,
%   \supervisors, \reporttype, \reportperiod;
%   optional \keywords{...}.
% In document: \maketitle for compact title block; \bib{basename} for bibliography.
%

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{qreport}[2026/12/11 Qyber report class]

\makeatletter

% ------------------------------------------------------------------------------
% Class options (mirroring qarticle/qthesis where sensible)
% ------------------------------------------------------------------------------

\newif\ifqreport@justify
\qreport@justifyfalse
\DeclareOption{raggedright}{\qreport@justifyfalse}
\DeclareOption{justified}{\qreport@justifytrue}

\newif\ifqreport@font@sans
\newif\ifqreport@font@serif
\newif\ifqreport@font@hacker
\newif\ifqreport@twoside
\newif\ifqreport@cite@harvard

\qreport@font@sanstrue
\qreport@font@seriffalse
\qreport@font@hackerfalse
\qreport@twosidefalse
\qreport@cite@harvardfalse

\DeclareOption{sans}{%
  \qreport@font@sanstrue
  \qreport@font@seriffalse
  \qreport@font@hackerfalse
}
\DeclareOption{serif}{%
  \qreport@font@sansfalse
  \qreport@font@seriftrue
  \qreport@font@hackerfalse
}
\DeclareOption{hacker}{%
  \qreport@font@sansfalse
  \qreport@font@seriffalse
  \qreport@font@hackertrue
}

\DeclareOption{harvard}{\qreport@cite@harvardtrue}
\DeclareOption{numeric}{\qreport@cite@harvardfalse}

\DeclareOption{twoside}{%
  \PassOptionsToClass{twoside}{article}%
  \qreport@twosidetrue
}
\DeclareOption{oneside}{%
  \PassOptionsToClass{oneside}{article}%
  \qreport@twosidefalse
}

% Obfuscation (LuaLaTeX only; the same as qthesis, local to this class)
\newif\ifqreport@noobfuscate
\qreport@noobfuscatetrue
\DeclareOption{noobfuscate}{\qreport@noobfuscatetrue}
\DeclareOption{obfuscate}{\qreport@noobfuscatefalse}

% Line spacing: single (default); onehalfspacing; linespread115/linespread12
\newif\ifqreport@onehalfspacing
\newif\ifqreport@linespread
\qreport@onehalfspacingfalse
\qreport@linespreadfalse
\DeclareOption{single}{\qreport@onehalfspacingfalse\qreport@linespreadfalse}
\DeclareOption{onehalfspacing}{\qreport@onehalfspacingtrue\qreport@linespreadfalse}
\DeclareOption{linespread115}{\qreport@onehalfspacingfalse\qreport@linespreadtrue\def\qreport@linespreadval{1.15}}
\DeclareOption{linespread12}{\qreport@onehalfspacingfalse\qreport@linespreadtrue\def\qreport@linespreadval{1.2}}

% Paragraph style: parskip (default) or parindent
\newif\ifqreport@parindent
\qreport@parindentfalse
\DeclareOption{parskip}{\qreport@parindentfalse}
\DeclareOption{parindent}{\qreport@parindenttrue}

% fullwidth = enable fullwidth environment and fullwidthfigure/fullwidthtable
\newif\ifqreport@fullwidth
\qreport@fullwidthfalse
\DeclareOption{fullwidth}{\qreport@fullwidthtrue}

% italic = section/subsection headings and captions in italic (default: bold/roman)
\newif\ifqreport@italic
\qreport@italicfalse
\DeclareOption{italic}{\qreport@italictrue}

% Unknown options -> pass through to article
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}

\ProcessOptions\relax

% ------------------------------------------------------------------------------
% Base class
% ------------------------------------------------------------------------------

\LoadClass[12pt,a4paper]{article}

% ------------------------------------------------------------------------------
% Packages (layout and behaviour)
% ------------------------------------------------------------------------------

\RequirePackage{iftex}
\ifPDFTeX
  % LY1 as well, for the one glyph T1 lacks that text uses: the ellipsis
  % (see \textellipsis below). T1, loaded last, stays the default.
  \RequirePackage[LY1,T1]{fontenc}%
  \RequirePackage[utf8]{inputenc}%
  \RequirePackage{lmodern}%
\fi

\RequirePackage{fix-cm}
% A4 with 2.5cm at the sides (at 12pt about 88 characters a line in sans
% and 83 in serif; 2cm would give 96, past comfortable reading) and 2cm at
% top and bottom: the running head sits in the top margin and the foot is
% empty. The head height is set with the page styles below; heightrounded
% makes the text height a whole number of lines.
\RequirePackage[a4paper,hmargin=2.5cm,top=2cm,bottom=2cm,headsep=24pt,heightrounded]{geometry}

% Float placement: relaxed to keep figures/tables near first reference
\renewcommand{\topfraction}{0.9}
\renewcommand{\bottomfraction}{0.7}
% At least a tenth of a page with top or bottom floats is text (LaTeX:
% 0.2): at 0.05 the text room, about two lines, could not hold a heading
% with the two lines kept with it, and the page overflowed.
\renewcommand{\textfraction}{0.1}
\renewcommand{\floatpagefraction}{0.8}
% A page of floats alone starts at the top, with the floats the usual
% \floatsep apart, instead of LaTeX's default of centring them vertically
% and spreading them over the page.
\setlength{\@fptop}{0pt}
\setlength{\@fpsep}{\floatsep}
\setlength{\@fpbot}{0pt plus 1fil}
\setlength{\@dblfptop}{0pt}
\setlength{\@dblfpsep}{\dblfloatsep}
\setlength{\@dblfpbot}{0pt plus 1fil}
\setcounter{topnumber}{4}
\setcounter{bottomnumber}{3}
\setcounter{totalnumber}{6}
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

\RequirePackage{graphicx}
% ragged2e before amsmath: ragged2e replaces \@arrayparboxrestore and warns
% that "Command \@arrayparboxrestore has changed" if amsmath has already
% extended it; loaded first, amsmath extends ragged2e's version instead.
\ifqreport@justify
  % Table cells, parboxes and minipages ragged right even in justified
  % text: their narrow measure leaves justified lines very loose.
  \RequirePackage[raggedrightboxes]{ragged2e}% allow \RaggedRight locally
\else
  \RequirePackage[document]{ragged2e}% document-wide ragged-right
\fi
\RequirePackage{amsmath,amsfonts,amssymb}
\RequirePackage[dvipsnames,svgnames]{xcolor}
\RequirePackage[tracking]{microtype}
\RequirePackage{setspace}
\RequirePackage{etoolbox}
\ifqreport@fullwidth
  \IfFileExists{changepage.sty}{%
    \RequirePackage[strict]{changepage}%
  }{%
    \IfFileExists{chngpage.sty}{%
      \RequirePackage[strict]{chngpage}%
    }{%
      \PackageWarning{qreport}{fullwidth option requires changepage or chngpage; fullwidth disabled}%
      \qreport@fullwidthfalse
    }%
  }%
\fi

% Citations: natbib with options matching class (harvard or numeric)
\ifqreport@cite@harvard
  \RequirePackage[authoryear,round,sort&compress,longnamesfirst]{natbib}%
  \bibpunct{(}{)}{;}{a}{,}{,}%
\else
  \RequirePackage[numbers,sort&compress,square]{natbib}%
  \bibpunct{[}{]}{,}{n}{,}{,}%
\fi
% Between bibliography entries: natbib's default is the list item spacing,
% 10pt at 12pt, close to a blank line.
\setlength{\bibsep}{4pt plus 1pt minus 1pt}

\RequirePackage{xurl}
\RequirePackage{hyperref}
% breakurl is for DVI output only: with pdfTeX writing PDF, hyperref links
% already break across lines and breakurl only warns that it is not needed.
\ifPDFTeX
  \ifnum\pdfoutput<1
    \RequirePackage[hyphenbreaks]{breakurl}%
  \fi
\fi

% Caption labels set off from the text: "Figure 1." in bold (italic under
% the italic option), the text in the caption font, at least 11pt.
\RequirePackage[font=small,labelsep=period,labelfont=bf]{caption}
\setlength{\abovecaptionskip}{6pt}%
% 6pt between a caption and its figure or table (the caption package puts
% it on the correct side); none on the far side, where the float
% separation already applies.
\setlength{\belowcaptionskip}{0pt}%
\ifqreport@italic
  \captionsetup{labelfont=it,textfont=it}%
\fi
\RequirePackage{textcomp}

% Under LuaTeX and XeTeX, a fontspec family of the given font with the given
% features, its NFSS name stored in the macro (for the tabular figures below).
\ExplSyntaxOn
\cs_new_protected:Npn \qreport@fontspecfamily #1#2#3
  { \fontspec_set_family:Nnn #1 {#3} {#2} }
\ExplSyntaxOff

% \qreport@withlig\setmainfont{name}{features} runs
% \setmainfont{name}[<TeX ligatures>,features], and
% \qreport@withligfam\macro{name}{features} runs \qreport@fontspecfamily likewise,
% with the features expanded first: they may hold \qreport@serifrenderer.
\def\qreport@withlig#1#2#3{%
  \edef\qreport@tmp{\noexpand#1{\unexpanded{#2}}[\qreport@lig,#3]}\qreport@tmp}
\def\qreport@withligfam#1#2#3{%
  \edef\qreport@tmp{\noexpand\qreport@fontspecfamily\noexpand#1{\unexpanded{#2}}{\qreport@lig,#3}}%
  \qreport@tmp}
% TeX ligatures with a straight " (see the font configuration below).
\def\qreport@textligatures{%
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
    \def\qreport@lig{Ligatures=TeXOff,RawFeature=+qtlig}%
    % HarfBuzz mode needs luaotfload with luaharfbuzz (TeX Live 2020 on).
    \ifnum\directlua{tex.sprint(luaotfload and luaotfload.harfbuzz and 1 or 0)}=1
      \def\qreport@serifrenderer{,Renderer=HarfBuzz}%
    \else
      \def\qreport@serifrenderer{}%
      \PackageInfo{qreport}{luaotfload has no HarfBuzz: Source Serif in node
        mode, without some kerning pairs after opening quotes}%
    \fi
  \else
    \def\qreport@serifrenderer{}%
    \def\qreport@lig{Ligatures=TeX}%
    % The mapping is in use if it turns `` into one glyph.
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \font\qreport@maptest="[SourceSerif4-Regular.otf]:mapping=qtex-text" at 10pt
      \font\qreport@maptestx="[SourceSerif4-Regular.otf]" at 10pt
      \setbox\z@\hbox{\qreport@maptest ``}%
      \setbox\tw@\hbox{\qreport@maptestx ``}%
      \ifdim\wd\z@<\wd\tw@
        \def\qreport@lig{Mapping=qtex-text}%
      \else
        \PackageInfo{qtex}{Mapping qtex-text not found, so XeTeX sets "
          as a closing quote}%
      \fi
    }{}%
  \fi
}

% Font configuration (sans default, serif, hacker, with optional Lua obfuscation)
% Every engine uses the same fonts: the pdfTeX packages below choose the
% OpenType versions through fontspec under LuaTeX and XeTeX, and newtxmath
% or newtxsf sets the mathematics, so fontspec is loaded with no-math.
% (fontspec used to load system fonts by name, "Source Sans Pro" and
% "Source Serif Pro"; Adobe renamed them Source Sans 3 and Source Serif 4,
% so the names were not found and the text fell back to TeX Gyre Heros or
% Termes, with Latin Modern Math.) Only obfuscation, which needs its own
% font files and is LuaLaTeX-only, still sets fonts with fontspec and
% unicode-math.
\newif\ifqreport@obfuscating
\qreport@obfuscatingfalse
\ifluatex \ifqreport@noobfuscate \else \qreport@obfuscatingtrue \fi \fi
\ifqreport@obfuscating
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
        tfmdata.qreport_obfuscated = true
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
      end, "qreport_obfuscate_full_embed")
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
              if tfm and tfm.qreport_obfuscated and perm[n.char] then
                n.char = PUA + perm[n.char]
              end
            elseif (n.id == hlist_id or n.id == vlist_id) and n.head then
              obfuscate_glyphs(n.head)
            end
          end
          return head
        end
        luatexbase.add_to_callback("pre_linebreak_filter", obfuscate_glyphs, "qreport_obfuscate")
        luatexbase.add_to_callback("pre_output_filter", obfuscate_glyphs, "qreport_obfuscate")
      }%
    }%
  }{%
    \PackageError{qreport}{%
      Obfuscation requires fonts/obfuscate-perm.lua.\MessageBreak
      Generate it with the build script (see README).%
    }{Then re-run LaTeX.}%
  }%
  \ifqreport@font@sans
    \IfFileExists{fonts/sans-obfuscated.otf}{%
      \def\qreport@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/sans-obfuscated-Bold.otf}{\g@addto@macro\qreport@obf@opts{,BoldFont=sans-obfuscated-Bold}}{}%
      \IfFileExists{fonts/sans-obfuscated-Italic.otf}{\g@addto@macro\qreport@obf@opts{,ItalicFont=sans-obfuscated-Italic}}{}%
      \IfFileExists{fonts/sans-obfuscated-BoldItalic.otf}{\g@addto@macro\qreport@obf@opts{,BoldItalicFont=sans-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/sans-obfuscated-SmallCaps.otf}{\g@addto@macro\qreport@obf@opts{,SmallCapsFont=sans-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/sans-obfuscated-Slanted.otf}{\g@addto@macro\qreport@obf@opts{,SlantedFont=sans-obfuscated-Slanted}}{}%
      \setmainfont{sans-obfuscated}[\qreport@obf@opts]%
      \setsansfont{sans-obfuscated}[\qreport@obf@opts]%
      \setmonofont{sans-obfuscated}[\qreport@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qreport}{%
        Obfuscation requires fonts/sans-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{Then re-run LaTeX.}%
    }%
  \fi
  \ifqreport@font@serif
    \IfFileExists{fonts/serif-obfuscated.otf}{%
      \def\qreport@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/serif-obfuscated-Bold.otf}{\g@addto@macro\qreport@obf@opts{,BoldFont=serif-obfuscated-Bold}}{}%
      \IfFileExists{fonts/serif-obfuscated-Italic.otf}{\g@addto@macro\qreport@obf@opts{,ItalicFont=serif-obfuscated-Italic}}{}%
      \IfFileExists{fonts/serif-obfuscated-BoldItalic.otf}{\g@addto@macro\qreport@obf@opts{,BoldItalicFont=serif-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/serif-obfuscated-SmallCaps.otf}{\g@addto@macro\qreport@obf@opts{,SmallCapsFont=serif-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/serif-obfuscated-Slanted.otf}{\g@addto@macro\qreport@obf@opts{,SlantedFont=serif-obfuscated-Slanted}}{}%
      \setmainfont{serif-obfuscated}[\qreport@obf@opts]%
      \setsansfont{serif-obfuscated}[\qreport@obf@opts]%
      \setmonofont{serif-obfuscated}[\qreport@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qreport}{%
        Obfuscation requires fonts/serif-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{Then re-run LaTeX.}%
    }%
  \fi
  \ifqreport@font@hacker
    \IfFileExists{fonts/hacker-obfuscated.otf}{%
      \def\qreport@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/hacker-obfuscated-Bold.otf}{\g@addto@macro\qreport@obf@opts{,BoldFont=hacker-obfuscated-Bold}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Italic.otf}{\g@addto@macro\qreport@obf@opts{,ItalicFont=hacker-obfuscated-Italic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-BoldItalic.otf}{\g@addto@macro\qreport@obf@opts{,BoldItalicFont=hacker-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-SmallCaps.otf}{\g@addto@macro\qreport@obf@opts{,SmallCapsFont=hacker-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Slanted.otf}{\g@addto@macro\qreport@obf@opts{,SlantedFont=hacker-obfuscated-Slanted}}{}%
      \setmainfont{hacker-obfuscated}[\qreport@obf@opts]%
      \setsansfont{hacker-obfuscated}[\qreport@obf@opts]%
      \setmonofont{hacker-obfuscated}[\qreport@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qreport}{%
        Obfuscation requires fonts/hacker-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{Then re-run LaTeX.}%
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
  \ifqreport@noobfuscate \else
    \PackageWarningNoLine{qreport}{Obfuscation is LuaLaTeX-only; using normal fonts}%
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
    \def\qreport@zifour#1#2{%
      \InputIfFileExists{#2zi4.fd}{}{}%
      \@ifundefined{#1+zi4}{}{%
        \DeclareFontShape{#1}{zi4}{m}{it}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sl}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{it}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sl}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sc}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sc}{<->ssub*zi4/b/n}{}}}%
    \qreport@zifour{T1}{t1}\qreport@zifour{OT1}{ot1}\qreport@zifour{LY1}{ly1}%
  \else
    \qreport@textligatures
    \defaultfontfeatures{}%
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \qreport@withlig\setmainfont{SourceSerif4}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}\qreport@serifrenderer}%
    }{}%
    \IfFontExistsTF{SourceSans3-Regular.otf}{%
      \qreport@withlig\setsansfont{SourceSans3}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}}%
    }{}%
    \qreport@withlig\setmonofont{Inconsolatazi4}{Extension=.otf,
      UprightFont=*-Regular,BoldFont=*-Bold,ItalicFont=*-Regular,
      BoldItalicFont=*-Bold,SlantedFont=*-Regular,BoldSlantedFont=*-Bold,
      SmallCapsFont=*-Regular,WordSpace=1}%
    % A document's own fontspec families keep fontspec's usual default.
    \defaultfontfeatures{Ligatures=TeX}%
  \fi
  \ifqreport@font@sans \renewcommand{\familydefault}{\sfdefault}\fi
  \ifqreport@font@serif \renewcommand{\familydefault}{\rmdefault}\fi
  \ifqreport@font@hacker \renewcommand{\familydefault}{\ttdefault}\fi
  % Figures: proportional in running text, tabular (every digit one width)
  % where digits must align: tables, lists of contents and formulas. The
  % tabular families are the Type1 TLF versions under pdfTeX and fontspec
  % families of the same files with Numbers=Tabular otherwise.
  \edef\qreport@prop@rm{\rmdefault}%
  \edef\qreport@prop@sf{\sfdefault}%
  \let\qreport@tab@rm\qreport@prop@rm
  \let\qreport@tab@sf\qreport@prop@sf
  \ifPDFTeX
    \IfFileExists{T1SourceSerifFour-TLF.fd}{\def\qreport@tab@rm{SourceSerifFour-TLF}}{}%
    \IfFileExists{T1SourceSansThree-TLF.fd}{\def\qreport@tab@sf{SourceSansThree-TLF}}{}%
  \else
    \qreport@withligfam\qreport@tab@rm{SourceSerif4}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}\qreport@serifrenderer}%
    \qreport@withligfam\qreport@tab@sf{SourceSans3}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}}%
  \fi
  % Mathematics: newtxmath with its serif italic letters under serif, and
  % newtxsf with sans italic letters and Greek under sans and hacker.
  \ifqreport@font@serif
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
    {\def\qreport@math@sf{SourceSansThree-TLF}}%
    {\def\qreport@math@sf{SourceSansPro-TLF}}%
  \IfFileExists{OT1SourceSerifFour-TLF.fd}%
    {\def\qreport@math@rm{SourceSerifFour-TLF}}%
    {\def\qreport@math@rm{SourceSerifPro-LF}}%
  \def\qreport@math@tt{zi4}%
  \ifqreport@font@sans \let\qreport@math@body\qreport@math@sf \let\qreport@math@it\qreport@math@sf \fi
  \ifqreport@font@serif \let\qreport@math@body\qreport@math@rm \let\qreport@math@it\qreport@math@rm \fi
  % Inconsolata has no italic: \mathit under hacker is Source Sans italic.
  \ifqreport@font@hacker \let\qreport@math@body\qreport@math@tt \let\qreport@math@it\qreport@math@sf \fi
  \DeclareSymbolFont{operators}{OT1}{\qreport@math@body}{m}{n}%
  \SetSymbolFont{operators}{bold}{OT1}{\qreport@math@body}{b}{n}%
  \DeclareSymbolFontAlphabet{\mathrm}{operators}%
  \DeclareMathAlphabet{\mathbf}{OT1}{\qreport@math@body}{b}{n}%
  \DeclareMathAlphabet{\mathit}{OT1}{\qreport@math@it}{m}{it}%
  \SetMathAlphabet{\mathit}{bold}{OT1}{\qreport@math@it}{b}{it}%
  \DeclareMathAlphabet{\mathsf}{OT1}{\qreport@math@sf}{m}{n}%
  \SetMathAlphabet{\mathsf}{bold}{OT1}{\qreport@math@sf}{b}{n}%
  \DeclareMathAlphabet{\mathtt}{OT1}{\qreport@math@tt}{m}{n}%
  \SetMathAlphabet{\mathtt}{bold}{OT1}{\qreport@math@tt}{b}{n}%
  % newtxmath defines \openbox (its end-of-proof square); amsthm defines the
  % same name with \newcommand and stops with "Command \openbox already
  % defined" in any document that loads it. Release the name for amsthm.
  \@ifundefined{openbox}{}{\let\openbox\relax}%
\fi

% Tabular figures: the roman and sans families become their tabular
% versions, and the current font follows if it is one of them (typewriter
% is tabular already). Local to the group it is used in.
\@ifundefined{qreport@tab@sf}{\let\qreport@tabularfigures\relax}{%
  \def\qreport@tabularfigures{%
    \let\rmdefault\qreport@tab@rm
    \let\sfdefault\qreport@tab@sf
    \edef\qreport@curfam{\f@family}%
    \ifx\qreport@curfam\qreport@prop@rm \fontfamily{\qreport@tab@rm}\selectfont\fi
    \ifx\qreport@curfam\qreport@prop@sf \fontfamily{\qreport@tab@sf}\selectfont\fi
  }%
}
\AtBeginEnvironment{tabular}{\qreport@tabularfigures}
\AtBeginEnvironment{tabular*}{\qreport@tabularfigures}
\AtBeginEnvironment{tabularx}{\qreport@tabularfigures}
\AtBeginEnvironment{longtable}{\qreport@tabularfigures}
\AtBeginEnvironment{tblr}{\qreport@tabularfigures}
\AtBeginEnvironment{longtblr}{\qreport@tabularfigures}
\AtBeginEnvironment{talltblr}{\qreport@tabularfigures}
% (After \makeatletter: parskip later patches \@starttoc at "\begingroup \makeatletter".)
\patchcmd{\@starttoc}{\makeatletter}{\makeatletter\qreport@tabularfigures}{}{}

% Small caps and emphasis under the hacker option: Inconsolata (zi4) has no
% small caps and no italic or slanted shape, so \scshape and \itshape fall
% back to upright with a font warning, and \emph is invisible. The class's
% own small caps use \qreport@scshape, which is upright under hacker; emphasis
% is bold there.
\ifqreport@font@hacker
  \let\qreport@scshape\upshape
  \IfFormatAtLeastTF{2020/10/01}{\DeclareEmphSequence{\bfseries}}{}%
\else
  \let\qreport@scshape\scshape
\fi

% Typewriter hyphenation. The typewriter fonts are declared with \hyphenchar
% -1, so a long \texttt word cannot break and runs into the margin. The
% selectfont hook enables hyphenation for whichever typewriter font is
% selected, at any size (kernel 2021-06 or later). Not under the hacker
% option, whose body font is typewriter.
\ifqreport@font@hacker\else
  \def\qreport@tthyphen{%
    \edef\qreport@curfamily{\f@family}%
    \edef\qreport@ttfamily{\ttdefault}%
    \ifx\qreport@curfamily\qreport@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qreport@tthyphen}}{}%
\fi

% Under the hacker option the body font is typewriter, and with \hyphenchar
% -1 a line cannot break even at an explicit hyphen: a compound such as
% Attribution-NonCommercial-ShareAlike ran into the margin. The hyphen
% character is set for the typewriter fonts as above, so explicit hyphens
% break, and \hyphenpenalty 10000 still keeps words from being hyphenated.
\ifqreport@font@hacker
  \def\qreport@tthyphen{%
    \edef\qreport@curfamily{\f@family}%
    \edef\qreport@ttfamily{\ttdefault}%
    \ifx\qreport@curfamily\qreport@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qreport@tthyphen}}{}%
  \hyphenpenalty=10000
\fi

% ------------------------------------------------------------------------------
% Layout defaults
% ------------------------------------------------------------------------------

\ifqreport@onehalfspacing
  \onehalfspacing
\else
  \ifqreport@linespread
    \linespread{\qreport@linespreadval}%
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
\ifqreport@justify\else \RaggedRight\fi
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

% Tight list style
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
\ifqreport@parindent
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

% Full-width content environments (extend into margin)
\newlength{\qreport@fullwidth@overhang}
\setlength{\qreport@fullwidth@overhang}{2cm}% 5mm from the paper edge
\ifqreport@fullwidth
  \newenvironment{fullwidth}{%
    \begin{adjustwidth}{-\qreport@fullwidth@overhang}{-\qreport@fullwidth@overhang}%
  }{%
    \end{adjustwidth}%
  }
  \newenvironment{fullwidthfigure}[1][htbp]{%
    \begin{figure}[#1]%
    \begin{adjustwidth}{-\qreport@fullwidth@overhang}{-\qreport@fullwidth@overhang}%
    \centering
  }{%
    \end{adjustwidth}%
    \end{figure}%
  }
  \newenvironment{fullwidthtable}[1][htbp]{%
    \begin{table}[#1]%
    \begin{adjustwidth}{-\qreport@fullwidth@overhang}{-\qreport@fullwidth@overhang}%
    \centering
  }{%
    \end{adjustwidth}%
    \end{table}%
  }
\else
  % Without the option -- or when changepage is unavailable, which disables
  % it above -- these must still exist, or a document that uses them stops
  % with "Environment fullwidthfigure undefined" rather than simply losing
  % the overhang. Degrade to ordinary floats.
  \newenvironment{fullwidth}{%
    \begingroup
  }{%
    \endgroup
  }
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

% Newthought: letterspaced small caps at paragraph start
\newskip\qreport@newthoughtskip
\setlength{\qreport@newthoughtskip}{1.0\baselineskip plus 0.5ex minus 0.2ex}
% The letterspaced phrase of \newthought sits in a box whose width is the
% same on every engine: its unspaced width plus 0.05em between characters.
% microtype letterspaces differently under pdfTeX, LuaTeX and XeTeX (up to
% 0.6pt a word), which changed how the rest of the paragraph broke.
\ExplSyntaxOn
\cs_new_protected:Npn \qreport@lsbox #1
  {
    \hbox_set:Nn \l_tmpa_box { \qreport@scshape #1 }
    \dim_set:Nn \l_tmpa_dim
      { \box_wd:N \l_tmpa_box + 0.05em * ( \str_count:n {#1} - 1 ) }
    \makebox [ \l_tmpa_dim ] [ l ] { \textls[50]{ \qreport@scshape #1 } }
  }
\ExplSyntaxOff
\@ifundefined{textls}{%
  \newcommand{\newthought}[1]{\par\vspace{\qreport@newthoughtskip}\noindent\textsc{#1}}%
}{%
  \newcommand{\newthought}[1]{\par\vspace{\qreport@newthoughtskip}\noindent\qreport@lsbox{#1}}%
}

% Math display spacing
% Compact display spacing. \normalsize resets the display skips, and it runs
% at \begin{document} and after every size change, so they are added to its
% internal definition (\normalsize<space>, the robust command's body).
\expandafter\g@addto@macro\csname normalsize\space\endcsname{%
  \abovedisplayskip 6\p@ \@plus2\p@ \@minus4\p@
  \belowdisplayskip 6\p@ \@plus2\p@ \@minus4\p@
}%
\normalsize

% Footnote rule
% Its height must net to zero (as LaTeX's does): the output routine does not
% budget for it, and extra height made pages with footnotes overfull.
\renewcommand{\footnoterule}{%
  \kern-3\p@
  \hrule width 0.4\columnwidth height 0.4pt
  \kern 2.6\p@
}

% Microtype and hyperref setup
\AtBeginDocument{%
  % \small, used for footnotes, captions and the bibliography, is 10.95pt at
  % 12pt: under the 11 point (11bp, 11.04pt) a word processor means, which
  % thesis rules such as Cardiff's set as the minimum. Make it 11bp.
  \def\qreport@smallsize{11.04}%
  \expandafter\patchcmd\csname small\space\endcsname{\@xipt}{\qreport@smallsize}{}%
    {\ClassWarningNoLine{qreport}{Could not set \string\small\space to 11bp}}%
  \renewcommand{\footnotesize}{\small}%
}
\microtypesetup{final,protrusion=true,nopatch=footnote}%
% The obfuscated fonts hold permuted glyphs and no accented letters:
% protrusion, set per character, would move the wrong shapes and warns for
% every accented letter in microtype's lists.
\ifqreport@obfuscating \microtypesetup{protrusion=false}\fi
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
\ifqreport@justify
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

% Redirect bare \cite to \citep and emit a warning
\renewcommand{\cite}{%
  \PackageWarning{qreport}{Use \string\citep\space or \string\citet\space instead of \string\cite}%
  \citep
}

% ------------------------------------------------------------------------------
% Section/subsection headings (titlesec)
% ------------------------------------------------------------------------------

\RequirePackage{titlesec}%
\ifqreport@italic
  \titleformat{\section}[hang]{\normalfont\Large\itshape\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\itshape\raggedright}{\thesubsection}{1em}{}%
\else
  \titleformat{\section}[hang]{\normalfont\Large\bfseries\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\bfseries\raggedright}{\thesubsection}{1em}{}%
\fi
\titlespacing*{\section}{0pt}{3.5ex plus 1ex minus .2ex}{2.3ex plus .2ex}%
\titlespacing*{\subsection}{0pt}{3.25ex plus 1ex minus .2ex}{1.5ex plus .2ex}%

% First paragraph after section: no indent when parindent option is set
% With parindent, LaTeX already leaves the first paragraph after a heading
% unindented. (A patch adding \noindent to \@afterheading started an empty
% paragraph after every heading: extra space before a following heading or
% list, and a lost \nobreak.)

% ------------------------------------------------------------------------------
% Page style (section-based running heads)
% ------------------------------------------------------------------------------

\RequirePackage{fancyhdr}
\newlength{\qreport@headruleheight}
\setlength{\qreport@headruleheight}{0.4pt}
\geometry{headheight=14.5pt}% through geometry, keeping the margins

\fancypagestyle{plain}{%
  \fancyhf{}%
  \ifqreport@twoside
    \fancyhead[LE,RO]{\thepage}%
    \fancyhead[LO,RE]{\textls[50]{\qreport@scshape\leftmark}}%
  \else
    \fancyhead[L]{\textls[50]{\qreport@scshape\leftmark}}%
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrulewidth}{\qreport@headruleheight}%
}
\fancypagestyle{empty}{%
  \fancyhf{}%
  \renewcommand{\headrulewidth}{0pt}%
  \renewcommand{\footrulewidth}{0pt}%
}

\pagestyle{plain}
\renewcommand{\sectionmark}[1]{\markboth{\ifnum\c@secnumdepth>\z@\thesection\ \fi#1}{}}
\renewcommand{\subsectionmark}[1]{\markright{\ifnum\c@secnumdepth>\m@ne\thesubsection\ \fi#1}}

% ------------------------------------------------------------------------------
% Abstract environment (optional)
% ------------------------------------------------------------------------------

\newif\ifqreport@haskeywords
\qreport@haskeywordsfalse
\newcommand{\qreport@keywords}{}%
\newcommand{\keywords}[1]{%
  \gdef\qreport@keywords{#1}%
  \ifstrempty{#1}{}{\qreport@haskeywordstrue}%
}

\renewenvironment{abstract}{%
  \par\vspace*{-\parskip}\vspace*{-\baselineskip}\noindent%
  \small
  \quotation
  \noindent\rule{\linewidth}{0.4pt}\par\vspace{0.1ex}\noindent%
}{%
  \ifqreport@haskeywords
    \par\vspace{0.25ex}\noindent\textbf{Keywords:}\ \qreport@keywords%
  \fi
  \par\vspace*{-\baselineskip}\vspace{1ex}%
  \noindent\rule{\linewidth}{0.4pt}%
  \endquotation
}

% ------------------------------------------------------------------------------
% Metadata and title block
% ------------------------------------------------------------------------------

\newcommand{\qreport@title}{}
% The date format without a language package: "11 December 2026". With
% babel, \today (title pages included) follows the document language.
\newcommand{\qreport@today}{\number\day\ \ifcase\month\or
  January\or February\or March\or April\or May\or June\or
  July\or August\or September\or October\or November\or December\fi
  \ \number\year}
\newcommand{\qreport@date}{\today}
\let\today\qreport@today
\newcommand{\qreport@candidate}{}
\newcommand{\qreport@studentid}{}
\newcommand{\qreport@programme}{}
\newcommand{\qreport@institution}{Your University}
\newcommand{\qreport@school}{}
\newcommand{\qreport@supervisors}{}
\newcommand{\qreport@reporttype}{}
\newcommand{\qreport@reportperiod}{}

\renewcommand{\title}[1]{\gdef\qreport@title{#1}}
\renewcommand{\date}[1]{\gdef\qreport@date{#1}}

\newcommand{\candidate}[1]{\gdef\qreport@candidate{#1}}
\newcommand{\studentid}[1]{\gdef\qreport@studentid{#1}}
\newcommand{\programme}[1]{\gdef\qreport@programme{#1}}
\newcommand{\institution}[1]{\gdef\qreport@institution{#1}}
\newcommand{\school}[1]{\gdef\qreport@school{#1}}
\newcommand{\supervisors}[1]{\gdef\qreport@supervisors{#1}}
\newcommand{\reporttype}[1]{\gdef\qreport@reporttype{#1}}
\newcommand{\reportperiod}[1]{\gdef\qreport@reportperiod{#1}}

% Fallback: if \author is used instead of \candidate, treat it as the candidate name.
\renewcommand{\author}[1]{\gdef\qreport@candidate{#1}}

% Compact, article-style title block at top of first page.
\renewcommand{\maketitle}{%
  \par
  \begingroup
    \if@twocolumn
      \ifnum \col@number=\@ne
        \@maketitle
      \else
        \twocolumn[\@maketitle]%
      \fi
    \else
      \global\@topnum\z@
      \@maketitle
    \fi
    \thispagestyle{empty}%
  \endgroup
  \setcounter{footnote}{0}%
  \let\thanks\relax
  \let\maketitle\relax
  \let\@maketitle\relax
}

\def\@maketitle{%
  \begin{center}%
    {\LARGE\bfseries \qreport@title\par}%
    \vspace{0.5ex}%
    {\large
      \lineskip .5em
      \ifx\qreport@candidate\@empty
      \else
        \qreport@candidate\par
      \fi
    }%
    \vspace{0.5ex}%
    {\normalsize
      \ifx\qreport@programme\@empty\else \qreport@programme\par\fi
      \ifx\qreport@school\@empty
        \qreport@institution\par
      \else
        \qreport@school, \qreport@institution\par
      \fi
      \ifx\qreport@studentid\@empty\else Student ID: \qreport@studentid\par\fi
      \ifx\qreport@supervisors\@empty\else Supervisors: \qreport@supervisors\par\fi
      \ifx\qreport@reporttype\@empty\else \qreport@reporttype\par\fi
      \ifx\qreport@reportperiod\@empty\else Reporting period: \qreport@reportperiod\par\fi
      \qreport@date\par
    }%
    \vspace{0.5ex}%
  \end{center}%
}

% Convenience: \maketitlewithabstract{...} = title + abstract block
\newcommand{\maketitlewithabstract}[1]{%
  \maketitle
  \begin{abstract}
    #1%
  \end{abstract}
}

% ------------------------------------------------------------------------------
% Bibliography helper
% ------------------------------------------------------------------------------

\renewcommand{\bibname}{References}

% DOIs from the bibliography style (plainnat prints \doi{...}) link to
% doi.org; the .bbl only provides \doi when it is undefined.
\providecommand{\doi}[1]{\href{https://doi.org/#1}{doi:\,\nolinkurl{#1}}}
\newcommand{\bib}[1]{%
  \ifqreport@cite@harvard
    \bibliographystyle{plainnat}% author-year citations; same reference list (with DOIs) as numeric
  \else
    \bibliographystyle{plainnat}%
  \fi
  \bibliography{#1}%
}

\makeatother

