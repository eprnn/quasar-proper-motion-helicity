# Can a single quasar proper-motion map measure gravitational-wave handedness?

**30 November 2026 edition (v2.0.0).** [Read the revised PDF](editions/v2.0.0/quasar-proper-motion-helicity.pdf) or [reproduce it from source](editions/v2.0.0/README.md). The earlier edition and its checks are described below.

[Read on alphaXiv](https://www.alphaxiv.org/abs/2611.quasar-proper-motion-helicity) · [Download the PDF](paper.pdf) · [Derivation and numerical checks](supplement/README.md) · [Typesetting source](paper.typ)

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
