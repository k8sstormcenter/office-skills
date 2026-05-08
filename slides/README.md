# slides

LaTeX (Beamer) slide template wired up with the SecurityNative background.

## Build

```bash
pdflatex -interaction=nonstopmode beamer-securitynative.tex
```

Produces `beamer-securitynative.pdf`.

## Customising

- Background: change `\pgfdeclareimage` path to swap in a different file
  from `../backgrounds/`.
- Font: defaults to Inter via the `inter` LaTeX package. Remove that line if
  you don't have it installed; Beamer will fall back to its default sans.
- Title slide vs. content: the template includes one of each — duplicate
  the `\begin{frame}…\end{frame}` block to add more.

## Notes

The background fills every slide (`\setbeamertemplate{background}`). Keep
your foreground content inside the safe area defined by the visible
artwork — the background includes design elements at the edges that
shouldn't be overlapped.
