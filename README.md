# Can a single quasar proper-motion map measure gravitational-wave handedness?

## Revised preprint · 12 December 2026

This preprint updates the layout, AI contributions and verification statement. It has not been peer reviewed.

**Can a single quasar proper-motion map measure gravitational-wave handedness?** · v2.0.2

[PDF](editions/v2.0.2/quasar-proper-motion-helicity.pdf) · [Source](editions/v2.0.2/paper-source.zip) · [Changes](editions/v2.0.2/EDITION-NOTES.md) · [GitHub release](https://github.com/eprnn/quasar-proper-motion-helicity/releases/tag/v2.0.2) · [Paper page](https://ernopirinen.com/research/quasar-proper-motion-helicity/) · [Zenodo](https://doi.org/10.5281/zenodo.25127686)

## Research and earlier materials

<!-- manuscript-edition:start -->
**Edition v2.0.1.** The first-page AI disclosure notice now aligns with the abstract. The scientific content is unchanged.

[Previous PDF](quasar-proper-motion-helicity.pdf) · [Editable source](editions/v2.0.1/quasar-proper-motion-helicity.tex) · [Reproduction guide](editions/v2.0.1/README.md)

[GitHub release](https://github.com/eprnn/quasar-proper-motion-helicity/releases/tag/v2.0.1) · [alphaXiv](https://www.alphaxiv.org/abs/2611.quasar-proper-motion-helicityv3) · [Earlier edition](https://github.com/eprnn/quasar-proper-motion-helicity/releases/tag/v2.0.0) · [Zenodo](https://doi.org/10.5281/zenodo.24695974)
<!-- manuscript-edition:end -->

[Read on alphaXiv](https://www.alphaxiv.org/abs/2611.quasar-proper-motion-helicityv3) · [Download the PDF](paper.pdf) · [Derivation and numerical checks](supplement/README.md) · [LaTeX source](quasar-proper-motion-helicity.tex)

A gravitational-wave background can favor one handedness. With a common observing schedule and the same real response at Earth, a single quasar proper-motion map has the same Gaussian probability law for either handedness at fixed intensity. Two maps of the same sky taken a quarter cycle apart can distinguish the signs. The paper gives the covariance proof and a synthetic survey in which unequal observation times restore a signed response. It reports no new observational limit.

## Reproduce the results

With Python 3 and NumPy installed, run these commands from the repository root.

```sh
python3 -W error supplement/replay.py
python3 -W error supplement/finite-source-check.py
```

The [supplement](supplement/README.md) specifies signs, seeds, quadrature, expected results and numerical tolerances. To rebuild the manuscript, run `typst compile paper.typ paper.pdf` with the Noto Serif, Noto Sans and DejaVu Math TeX Gyre fonts installed.

## Formal proof coverage

Lean checks the common-phase covariance identity for finite real responses, the disappearance of signed helicity, and a quarter-cycle example that recovers its sign. Starting from a centered Gaussian source with the stated real and imaginary covariances, Lean also proves equality of the full output probability laws for different signed helicities, including singular covariance. The observing schedule determines whether a real catalogue meets the common-phase assumption. [Theorems, assumptions and build instructions](lean/README.md)

## Authorship

Erno Pirinen directed the research and is the responsible human author. Astra led the analysis and drafting. Opus and Neon challenged the inference and checked the conventions. AI agents performed the derivations and synthetic checks. Independent specialist review is pending.
