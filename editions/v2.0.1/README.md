# Can a single quasar proper-motion map measure gravitational-wave handedness?

**Edition v2.0.1.** This typesetting patch aligns the first-page AI disclosure notice with the abstract. It keeps the research and replay instructions from v2.0.0. Historical links in the guide identify their original editions.

[GitHub release](https://github.com/eprnn/quasar-proper-motion-helicity/releases/tag/v2.0.1) · [alphaXiv](https://www.alphaxiv.org/abs/2611.quasar-proper-motion-helicityv3) · [Earlier edition](https://github.com/eprnn/quasar-proper-motion-helicity/releases/tag/v2.0.0)

# Can a single quasar proper-motion map measure gravitational-wave handedness?

Erno Pirinen · 30 November 2026 · LaTeX edition

[Read the manuscript PDF](quasar-proper-motion-helicity.pdf). This editable LaTeX edition restyles the 30 November technical Comment and retains its scientific content. The first public edition used Typst. The source uses the common A4 research-paper style.

## Build the manuscript

From this directory, use Tectonic 0.17.0 with its LaTeX bundle. Typst is not a dependency.

```sh
sha256sum --strict -c SHA256SUMS
SOURCE_DATE_EPOCH=1796054400 tectonic quasar-proper-motion-helicity.tex
```

## Reproduce the numerical and formal checks

With Python and NumPy installed, run the two numerical scripts from this directory. See [numerical model and expected output](supplement/README.md).

```sh
OPENBLAS_NUM_THREADS=1 python3 -B -W error supplement/replay.py
OPENBLAS_NUM_THREADS=1 python3 -B -W error supplement/finite-source-check.py
```

Follow the [Lean instructions](lean/README.md) for the pinned environment and proof scope. The proof files and numerical scripts match the previous companion. The [provenance and rights notes](RIGHTS-AND-PROVENANCE.md) identify the upstream version and reserved rights.
