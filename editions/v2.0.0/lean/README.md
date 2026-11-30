# Lean proof of the common-phase covariance null

This formalizes the covariance identity used in *Can a single quasar proper-motion map measure gravitational-wave handedness?* The Lean file concerns the measurement algebra. It uses no observational data.

## The proved claim

Let $K_{ij}=\mathbb E[h_i\overline{h_j}]$ be the ordinary covariance of centered analytic mode amplitudes with zero pseudo-covariance. Let $R_{ai}$ be any real response from a finite set of modes to measured coordinates. For a common complex filter $W$ the real readout has covariance entries
$$
 C_{ab}
 =\tfrac12\Re\sum_{i,j} W R_{ai} K_{ij}\overline{W R_{bj}}
 =\tfrac{|W|^2}{2}\sum_{i,j} R_{ai}R_{bj}\Re K_{ij}.
$$
The proof covers arbitrary dimensions and arbitrary real row gains. A row-dependent gain $g_a$ with filter coefficient $Wg_a$ can be absorbed in $R$. Real selection, weights and linear fits can all be included in $R$ when the common-phase model applies. Each frequency bin may have its own common $W$. In a model that adds independent bins, the finite sum of their covariance contributions inherits the null.

In particular, at fixed base covariance, changing $V$ in $K=K_0+iVH$ leaves every output covariance entry unchanged for any real $H$. The algebra includes the physical case $H^\mathsf{T}=-H$. Skew-symmetry and positive semidefiniteness are constraints on a physical covariance input. The projection identity itself holds for all kernels.

The theorem names in *QuasarCovariance.lean* are

- **quadratureMoment_proper** checks the factor $1/2$ when the pseudo-covariance vanishes.
- **readCovariance_commonPhase** proves the entrywise identity above.
- **readCovariance_helicityIndependentWithRealGains** proves equality of all covariance entries for arbitrary $V$ and $V'$ with filters $Wg_a$.
- **stokesCovariance_offDiagonal** and **stokesCovariance_commonPhase** instantiate and check the plus/cross signs. The convention in the Comment is $P_{SS'}=\mathbb E[\overline{h_S}h_{S'}]$ and $P_{\times+}=+iV/2$, so $K=P^\mathsf{T}$ has $K_{+\times}=+iV/2$ and $K_{\times+}=-iV/2$. [Jaraba et al., Eqs. (2.3)–(2.4)](https://doi.org/10.1088/1475-7516/2025/08/057)
- **relativePhase** verifies the term $-\Im(W_a\overline{W_b})\Im K_{ij}$ when output filter phases differ. **stokesCovariance_quarterPhase** uses unit filter magnitudes, $W_+=1$ and $W_\times=-i$, with identity response. The real plus/cross covariance is $-V/4$ in that example.

## Scope of the formalization

The file expands the second-moment formula algebraically. It takes the centered analytic model and its zero pseudo-covariance as physical inputs. It does not formalize the derivation of properness from stationarity, the general expectation or measure-theoretic construction, or the angular GW response. The Gaussian module proves equality of probability laws for centered Gaussian measures with equal coordinate covariances. It handles singular covariance directly. The joint theorem applies this directly to the common-phase covariance, including the signed plus/cross convention, given the actual Gaussian readout moments. The physical readout theorem starts from two centered Gaussian source laws with the specified proper complex spectral blocks. It builds the actual real-linear measurement on those sources and proves that the two pushforward measures coincide at a common observing phase. The proof also checks the Stokes sign convention. Survey schedules and the physical derivation of the source hypotheses are separate. [Source model, theorem and replay](GAUSSIAN-READOUT.md) · [Verified axioms](LIFT-CHECKED.txt) [Combined theorem](QuasarReadoutLaw.lean) [Gaussian theorems and replay](GAUSSIAN-LAW.md) · [Verified axioms](GAUSSIAN-CHECKED.txt)

The common-phase hypothesis is essential. Distinct complex time phases or complex finite-distance propagation kernels are outside the null unless their phases can be absorbed into a common scalar and a real response. The quarter-phase lemma checks the sign of a simple algebraic example. The file does not compute actual catalogue transfers, finite-distance kernels, sky limits, estimator posteriors or a timed full-sky likelihood.

## Replay

The source pins Lean **4.24.0** and mathlib commit **f897ebcf72cd16f89ab4577d0c826cd14afaafc7**, the mathlib **v4.24.0** release. From this directory with Elan and Lake available, resolve the pinned dependency, fetch compiled imports, then check the source:

    lake update
    lake exe cache get Mathlib.Data.Complex.BigOperators Mathlib.Algebra.BigOperators.Fin Mathlib.Tactic.NormNum Mathlib.Tactic.Ring
    lake --wfail build
    lake env lean --trust=0 QuasarReadoutLaw.lean

For an existing checkout of the same mathlib revision with these imports compiled, pass the absolute path of *QuasarCovariance.lean* to the same **lake env lean** command from that checkout. [Lean 4.24.0](https://github.com/leanprover/lean4/releases/tag/v4.24.0), [Pinned mathlib revision](https://github.com/leanprover-community/mathlib4/tree/f897ebcf72cd16f89ab4577d0c826cd14afaafc7)

Compiler verification used Lean **4.24.0**, commit **797c613eb9b6d4ec95db23e3e00af9ac6657f24b**, with prebuilt mathlib imports, `--trust=0`, and warnings treated as errors. The included axiom inspection reports only **propext**, **Classical.choice** and **Quot.sound** for all nine printed theorems.
