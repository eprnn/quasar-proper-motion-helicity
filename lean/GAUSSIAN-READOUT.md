# Gaussian readout for the common-phase astrometric model

This package connects the finite covariance algebra in *Can a single quasar proper-motion map measure gravitational-wave handedness?* to the probability law of the actual real readout.

## Model and result

A source law is a mathlib Gaussian measure on **EuclideanSpace ℝ (Mode × Bool)**, with a finite set of modes. The false coordinate of each mode is its real part and the true coordinate is its imaginary part. The coordinates are centered. For the ordinary analytic covariance $K_{ij}=\mathbb E[h_i\overline{h_j}]$ and zero pseudo-covariance, the assumed real blocks in **HasProperSpectrum** are
$$
 \begin{pmatrix}
 \operatorname{Cov}(\Re h_i,\Re h_j) & \operatorname{Cov}(\Re h_i,\Im h_j) \\
 \operatorname{Cov}(\Im h_i,\Re h_j) & \operatorname{Cov}(\Im h_i,\Im h_j)
 \end{pmatrix}
 =\tfrac12
 \begin{pmatrix}
 \Re K_{ij} & -\Im K_{ij}\\
 \Im K_{ij} & \Re K_{ij}
 \end{pmatrix}.
$$
These are hypotheses about the **source** measure. The package does not take any output moments or output equality as hypotheses.

**readout** is the continuous real-linear map into **EuclideanSpace ℝ Read** whose coordinate $a$ is $\Re\sum_i W_a R_{ai} h_i$ for a finite real response $R$. Lean verifies the pointwise rule, the map's measurability, preservation of Gaussianity and zero coordinate means under pushforward, and the identity between its actual coordinate covariances and **QuasarCovariance.readCovariance**.

**readout_law_helicityIndependent** proves equality of the actual pushforward measures for two centered Gaussian source laws with spectra $K_0+i vH$ and $K_0+i v'H$, for the same base spectrum $K_0$ and a common scalar filter with real row gains $W_a=Wg_a$. The proof applies the previous covariance theorem and **centered_gaussian_eq_of_coordinateCovariances** to the Gaussian pushforwards. It covers $v=+V,0,-V$ and singular source or output covariances. **readout_covariance_stokes** checks the Comment's specific plus/cross signs at fixed intensity and a common filter.

The formalization starts with a finite Gaussian measure satisfying the displayed source blocks. It does not derive those blocks from wave propagation, prove stationarity implies properness, construct such a source for arbitrary $K$, or calibrate a catalogue with distinct complex time phases or finite propagation phases.

## Replay and source pins

The package targets Lean **4.24.0** and mathlib commit **f897ebcf72cd16f89ab4577d0c826cd14afaafc7**. Its two companion sources are verbatim copies, pinned for a standalone replay.

- **QuasarCovariance.lean** SHA256 **a4e292490a4ffa2ef4c3ac0f1d96dffc64d101580541f869aea012346164ec54**.
- **GaussianLaw.lean** SHA256 **9d80a7b8e9f916f59f65881bc23fa78bce33a79499e1bb1e304eedfccd2fafd9**.

From this directory with Elan and Lake available:

    lake update
    lake exe cache get Mathlib.Probability.Distributions.Gaussian.Basic Mathlib.Analysis.InnerProductSpace.PiL2 Mathlib.Data.Complex.BigOperators Mathlib.Algebra.BigOperators.Fin Mathlib.Tactic.NormNum Mathlib.Tactic.Ring
    lake build
    lake env lean --trust=0 -DwarningAsError=true GaussianLift.lean

When adding just **GaussianLift.lean** to an existing release, its imported modules can be supplied by the existing byte-identical companion sources. [Lean 4.24.0](https://github.com/leanprover/lean4/releases/tag/v4.24.0), [Pinned mathlib revision](https://github.com/leanprover-community/mathlib4/tree/f897ebcf72cd16f89ab4577d0c826cd14afaafc7)
