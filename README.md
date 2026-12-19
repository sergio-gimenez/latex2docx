# latex2docx

[![Buy me a coffee on Ko-fi](https://img.shields.io/badge/Ko--fi-buy%20me%20a%20coffee-FF6433?logo=kofi&logoColor=white)](https://ko-fi.com/sergiogimenez)

Convert LaTeX papers to Word (`.docx`) from source, with bibliography resolution and cleanup of LaTeX-specific artifacts.

Unlike PDF-to-DOCX converters, this tool works directly from your `.tex` source, producing much cleaner output with proper text, resolved citations, and structured headings.

## Requirements

- [pandoc](https://pandoc.org/installing.html) (>= 2.11)

## Usage

```bash
# Basic: auto-detects .bib file in the same directory
./latex2docx.sh paper.tex

# Specify output path
./latex2docx.sh paper.tex output.docx

# Specify bibliography explicitly
./latex2docx.sh paper.tex output.docx references.bib
```

## What it does

1. Converts LaTeX to DOCX via `pandoc --from=latex`
2. Resolves `\cite{}` references using `--citeproc` with your `.bib` file (auto-detected from `\bibliography{}` or the first `.bib` in the directory)
3. Applies a Lua cleanup filter that strips:
   - `\todo{}` margin notes (todonotes package)
   - Word count macros
   - Broken TikZ/image artifacts

## Known limitations

- **TikZ figures**: stripped by the filter since pandoc cannot render them. Re-insert them manually in Word, or pre-render them as PNG/PDF and use `\includegraphics` instead.
- **Algorithm environments**: converted as plain text, losing pseudocode formatting.
- **Complex display math**: some multi-line equations may render as raw TeX. Simple inline math (`$...$`) works fine.
- **Custom document classes** (e.g., `elsarticle`, `IEEEtran`): frontmatter macros like `\affiliation`, `\corref` may not convert cleanly. The body text is unaffected.

## Customization

Edit `filters/cleanup.lua` to add your own cleanup rules. For example, to strip custom review-comment macros:

```lua
-- Add to the drop_phrases table:
local drop_phrases = {
  "Word count:",
  "TODO",           -- your custom patterns
}
```

## License

MIT
