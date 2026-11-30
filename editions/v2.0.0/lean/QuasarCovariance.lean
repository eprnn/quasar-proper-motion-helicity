import Mathlib.Data.Complex.BigOperators
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# The common-phase null for a real astrometric readout

We model covariance kernels by their entries. A finite set of analytic input
modes is read through an arbitrary real response and an optional complex
factor for each output. The observed coordinates are real quadratures.
-/

open scoped BigOperators ComplexConjugate

namespace QuasarCovariance

/-- The algebraic real second moment from an ordinary complex covariance and
a pseudo-covariance. For centered inputs, expand the product of real parts
using each variable plus its conjugate. -/
noncomputable def quadratureMoment (ordinary pseudo : ℂ) : ℝ :=
  (pseudo + ordinary + conj ordinary + conj pseudo).re / 4

theorem quadratureMoment_proper (ordinary : ℂ) :
    quadratureMoment ordinary 0 = ordinary.re / 2 := by
  simp [quadratureMoment]
  ring

/-- The output covariance under the proper-complex assumption. The entries of
the analytic input covariance have order E[hᵢ conj(hⱼ)]. The response and
filter precede the operation of taking the real part of each read. -/
noncomputable def readCovariance {Mode Read : Type*} [Fintype Mode]
    (response : Read → Mode → ℝ) (filter : Read → ℂ) (covariance : Mode → Mode → ℂ)
    (a b : Read) : ℝ :=
  quadratureMoment
    (∑ i, ∑ j, (filter a * (response a i : ℂ)) * covariance i j *
      conj (filter b * (response b j : ℂ))) 0

/-- A phase difference can turn an imaginary input covariance into a real
output cross-covariance. The imaginary component enters with a minus sign. -/
theorem relativePhase (wa wb kernel : ℂ) (ra rb : ℝ) :
    ((wa * (ra : ℂ)) * kernel * conj (wb * (rb : ℂ))).re =
      ra * rb * ((wa * conj wb).re * kernel.re - (wa * conj wb).im * kernel.im) := by
  simp [Complex.mul_re, Complex.mul_im]
  ring

private theorem commonPhaseTerm (w kernel : ℂ) (ra rb : ℝ) :
    ((w * (ra : ℂ)) * kernel * conj (w * (rb : ℂ))).re =
      Complex.normSq w * (ra * rb * kernel.re) := by
  rw [relativePhase]
  simp [Complex.mul_re, Complex.mul_im, Complex.normSq_apply]
  ring

/-- Every entry of the real covariance depends only on the entrywise real part
of the analytic covariance. Real row amplitudes can be absorbed in response. -/
theorem readCovariance_commonPhase {Mode Read : Type*} [Fintype Mode]
    (response : Read → Mode → ℝ) (w : ℂ) (covariance : Mode → Mode → ℂ) (a b : Read) :
    readCovariance response (fun _ => w) covariance a b =
      Complex.normSq w * (∑ i, ∑ j, response a i * response b j * (covariance i j).re) / 2 := by
  simp only [readCovariance, quadratureMoment_proper, Complex.re_sum, commonPhaseTerm]
  simp only [Finset.mul_sum]

/-- Real output-dependent amplitudes can be included in the real response,
even when the observed channels have different gains or opposite real signs. -/
theorem readCovariance_absorbRealGains {Mode Read : Type*} [Fintype Mode]
    (response : Read → Mode → ℝ) (gain : Read → ℝ) (w : ℂ)
    (covariance : Mode → Mode → ℂ) :
    readCovariance response (fun a => w * (gain a : ℂ)) covariance =
      readCovariance (fun a i => gain a * response a i) (fun _ => w) covariance := by
  funext a b
  simp [readCovariance, Complex.ofReal_mul, mul_assoc]

/-- The actual helicity parameter multiplying an imaginary real-valued kernel
disappears from the common-phase real covariance. This holds for every real
kernel, including the skew-symmetric kernel of physical helicity. -/
theorem readCovariance_helicityIndependent {Mode Read : Type*} [Fintype Mode]
    (response : Read → Mode → ℝ) (w : ℂ) (base : Mode → Mode → ℂ)
    (helicityKernel : Mode → Mode → ℝ) (v v' : ℝ) :
    readCovariance response (fun _ => w)
        (fun i j => base i j + Complex.I * (v * helicityKernel i j : ℝ)) =
      readCovariance response (fun _ => w)
        (fun i j => base i j + Complex.I * (v' * helicityKernel i j : ℝ)) := by
  funext a b
  simp [readCovariance_commonPhase, Complex.mul_re]

/-- A common complex factor with real row gains is sufficient. Both signs of
the helicity parameter, and zero, have exactly the same real covariance. -/
theorem readCovariance_helicityIndependentWithRealGains {Mode Read : Type*} [Fintype Mode]
    (response : Read → Mode → ℝ) (gain : Read → ℝ) (w : ℂ)
    (base : Mode → Mode → ℂ) (helicityKernel : Mode → Mode → ℝ) (v v' : ℝ) :
    readCovariance response (fun a => w * (gain a : ℂ))
        (fun i j => base i j + Complex.I * (v * helicityKernel i j : ℝ)) =
      readCovariance response (fun a => w * (gain a : ℂ))
        (fun i j => base i j + Complex.I * (v' * helicityKernel i j : ℝ)) := by
  simp only [readCovariance_absorbRealGains]
  exact readCovariance_helicityIndependent _ w base helicityKernel v v'

/-- The plus/cross covariance K = Pᵀ in the Comment's convention
Pₛₛ′ = E[conj(hₛ) hₛ′] and Pₓ₊ = i V / 2. Index 0 is plus, 1 is cross. -/
noncomputable def stokesCovariance (intensity helicity : ℝ) (a b : Fin 2) : ℂ :=
  if a = b then (intensity : ℂ) / 2
  else if a = 0 then Complex.I * (helicity : ℂ) / 2
  else -(Complex.I * (helicity : ℂ) / 2)

theorem stokesCovariance_offDiagonal (intensity helicity : ℝ) :
    stokesCovariance intensity helicity 0 1 = Complex.I * (helicity : ℂ) / 2 ∧
    stokesCovariance intensity helicity 1 0 = -(Complex.I * (helicity : ℂ) / 2) := by
  norm_num [stokesCovariance]

theorem stokesCovariance_commonPhase {Read : Type*}
    (response : Read → Fin 2 → ℝ) (w : ℂ) (intensity v v' : ℝ) :
    readCovariance response (fun _ => w) (stokesCovariance intensity v) =
      readCovariance response (fun _ => w) (stokesCovariance intensity v') := by
  funext a b
  simp only [readCovariance_commonPhase, Fin.sum_univ_two]
  simp [stokesCovariance, Complex.mul_re]

/-- Boundary example. The measurements select the plus and cross channels.
Their quarter-cycle relative phase makes the real cross entry equal −V/4.
This is a two-channel algebra check with unit analytic filter magnitudes. -/
theorem stokesCovariance_quarterPhase (intensity helicity : ℝ) :
    readCovariance (fun a b : Fin 2 => if a = b then 1 else 0)
        (fun a => if a = 0 then 1 else -Complex.I) (stokesCovariance intensity helicity) 0 1 =
      -helicity / 4 := by
  norm_num [readCovariance, quadratureMoment_proper, Fin.sum_univ_two, stokesCovariance,
    Complex.mul_re, Complex.mul_im, Complex.div_re]
  ring

end QuasarCovariance

#print axioms QuasarCovariance.quadratureMoment_proper
#print axioms QuasarCovariance.relativePhase
#print axioms QuasarCovariance.readCovariance_commonPhase
#print axioms QuasarCovariance.readCovariance_absorbRealGains
#print axioms QuasarCovariance.readCovariance_helicityIndependent
#print axioms QuasarCovariance.readCovariance_helicityIndependentWithRealGains
#print axioms QuasarCovariance.stokesCovariance_offDiagonal
#print axioms QuasarCovariance.stokesCovariance_commonPhase
#print axioms QuasarCovariance.stokesCovariance_quarterPhase
