# slides

LaTeX (Beamer) slide template wired up with the SecurityNative background.

## Build

With a local TeX Live install:

```bash
pdflatex -interaction=nonstopmode beamer-securitynative.tex
```

Or, with no local LaTeX — uses a Docker-based TeX Live:

```bash
./compile.sh                          # compiles beamer-securitynative.tex
./compile.sh other.tex                # any other .tex file in this dir
./compile.sh -p 2 file.tex            # multiple pdflatex passes (refs/TOC)
./compile.sh -i texlive/texlive:latest-medium file.tex   # smaller image
```

Either path produces `beamer-securitynative.pdf` (or matching name).

The Docker variant pulls `texlive/texlive:latest` on first run (~5 GB).
Override with the `OFFICE_SKILLS_TEXLIVE_IMAGE` env var or the `-i` flag if
you want a smaller image — note that `latest-basic` may lack the `inter`
font package the default template uses.

## Customising

- Background: change `\pgfdeclareimage` path to swap in a different file
  from `../backgrounds/`.
- Font: defaults to Barlow (CNCF primary typeface) via the `barlow`
  LaTeX package. Install with `tlmgr install barlow` or via your distro's
  TeX Live extras. Swap in a different package (e.g. `inter`,
  `roboto`) if you want a different typeface.
- Title slide vs. content: the template includes one of each — duplicate
  the `\begin{frame}…\end{frame}` block to add more.

## Notes

The background fills every slide (`\setbeamertemplate{background}`). Keep
your foreground content inside the safe area defined by the visible
artwork — the background includes design elements at the edges that
shouldn't be overlapped.
