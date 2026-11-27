# Finite real Gaussian laws and coordinate covariance

This proof addresses the Gaussian-law step in *Can a single quasar proper-motion map measure gravitational-wave handedness?*

## Proved statement

**centered_gaussian_eq_of_coordinateCovariances** applies to two measures on mathlib's **EuclideanSpace ℝ Index**, with any finite index type. Both measures satisfy mathlib's existing **ProbabilityTheory.IsGaussian** predicate. If every coordinate expectation is zero for both measures and every pairwise coordinate covariance agrees, the measures are equal. The statement covers singular covariances, including dimension zero. **gaussian_eq_of_coordinateMoments** gives the version with equal, possibly nonzero means. **centered_gaussian_eq_dirac_of_zeroCovariance** checks the fully degenerate case and identifies its law as the point mass at the origin.

The proof writes an arbitrary continuous linear form as a weighted sum of coordinates. Its expectation is the corresponding weighted sum of coordinate means. Its variance is the quadratic form in the coordinate covariances. Mathlib's **IsGaussian.map_eq_gaussianReal** then gives equal one-dimensional Gaussian laws for every such form. Their characteristic functions agree at 1, which gives agreement of **charFunDual** and hence equality of the original measures by **Measure.ext_of_charFunDual**. The proof uses no inverse matrix or density. [Mathlib Gaussian predicate and projection theorem](https://github.com/leanprover-community/mathlib4/blob/f897ebcf72cd16f89ab4577d0c826cd14afaafc7/Mathlib/Probability/Distributions/Gaussian/Basic.lean), [Mathlib characteristic-function uniqueness](https://github.com/leanprover-community/mathlib4/blob/f897ebcf72cd16f89ab4577d0c826cd14afaafc7/Mathlib/MeasureTheory/Measure/CharacteristicFunction.lean)

## Relation to the covariance algebra

Apply the centered theorem after identifying the entries of the actual output covariance with the entries established by the common-phase covariance proof. Mathlib's **ProbabilityTheory.isGaussian_map** supplies Gaussianity for a continuous real-linear readout of a Gaussian source once the source and readout have been represented as a measure and map. The companion covariance result and this equality-in-law theorem use compatible finite coordinate indexing. This package does not construct a complex gravitational-wave probability model, derive its properness from stationarity, or identify the abstract covariance readout with the pushforward covariance of that model. [Mathlib Gaussian pushforward theorem](https://github.com/leanprover-community/mathlib4/blob/f897ebcf72cd16f89ab4577d0c826cd14afaafc7/Mathlib/Probability/Distributions/Gaussian/Basic.lean)

## Replay

The package pins Lean **4.24.0** and mathlib commit **f897ebcf72cd16f89ab4577d0c826cd14afaafc7**. In this directory, an Elan-managed installation can resolve the dependency and compile the source as follows.

    lake update
    lake exe cache get Mathlib.Probability.Distributions.Gaussian.Basic Mathlib.Analysis.InnerProductSpace.PiL2 Mathlib.Tactic.NormNum
    lake env lean --trust=0 GaussianLaw.lean

An existing installation of the same revision can run the final command with this source's absolute path from the mathlib checkout. [Lean 4.24.0](https://github.com/leanprover/lean4/releases/tag/v4.24.0), [Pinned mathlib revision](https://github.com/leanprover-community/mathlib4/tree/f897ebcf72cd16f89ab4577d0c826cd14afaafc7)
