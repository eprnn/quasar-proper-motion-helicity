import Mathlib.Probability.Distributions.Gaussian.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import QuasarCovariance
import GaussianLaw

/-!
# Actual moments of the finite real astrometric readout

The analytic source is modeled by a Gaussian law on the real and imaginary
coordinates together. The four real covariance blocks are inputs to the
model and express an ordinary spectrum K and zero pseudo-covariance.
-/

open MeasureTheory ProbabilityTheory NormedSpace
open scoped BigOperators ComplexConjugate

namespace QuasarGaussianLift

variable {Mode Read : Type*} [Fintype Mode] [Fintype Read]

/-- False tags the real quadrature and true tags the imaginary quadrature. -/
abbrev Source (Mode : Type*) := EuclideanSpace ℝ (Mode × Bool)

/-- Reconstruct the analytic coordinate from its two real components. -/
def analyticCoordinate (x : Source Mode) (i : Mode) : ℂ :=
  ⟨x (i, false), x (i, true)⟩

/-- The real covariance entries for the ordinary analytic covariance
K_ij = E[h_i conj h_j] and zero pseudo-covariance.
For centered inputs, centering and these blocks specify the stated moments. -/
structure HasProperSpectrum (μ : Measure (Source Mode)) (K : Mode → Mode → ℂ) : Prop where
  real_real : ∀ i j, covariance (fun x => x (i, false)) (fun x => x (j, false)) μ =
    (K i j).re / 2
  real_imag : ∀ i j, covariance (fun x => x (i, false)) (fun x => x (j, true)) μ =
    -(K i j).im / 2
  imag_real : ∀ i j, covariance (fun x => x (i, true)) (fun x => x (j, false)) μ =
    (K i j).im / 2
  imag_imag : ∀ i j, covariance (fun x => x (i, true)) (fun x => x (j, true)) μ =
    (K i j).re / 2

/-- One mode contributes Re(c h_i), a continuous real-linear form. -/
noncomputable def modeForm (c : ℂ) (i : Mode) : StrongDual ℝ (Source Mode) :=
  c.re • EuclideanSpace.proj (i, false) - c.im • EuclideanSpace.proj (i, true)

private theorem modeForm_apply (c : ℂ) (i : Mode) (x : Source Mode) :
    modeForm c i x = c.re * x (i, false) - c.im * x (i, true) := by
  simp [modeForm]

/-- The real readout of a finite complex filter and real response. -/
noncomputable def readout (R : Read → Mode → ℝ) (W : Read → ℂ) :
    Source Mode →L[ℝ] EuclideanSpace ℝ Read :=
  (EuclideanSpace.equiv Read ℝ).symm.toContinuousLinearMap.comp
    (ContinuousLinearMap.pi fun a => ∑ i, modeForm (W a * (R a i : ℂ)) i)

theorem readout_apply (R : Read → Mode → ℝ) (W : Read → ℂ) (x : Source Mode) (a : Read) :
    readout R W x a = ∑ i, modeForm (W a * (R a i : ℂ)) i x := by
  change (∑ i, modeForm (W a * (R a i : ℂ)) i) x = _
  simp [ContinuousLinearMap.sum_apply]

/-- The constructed continuous real-linear map implements the analytic
measurement rule, namely the real part of the complex filtered sum. -/
theorem readout_eq_realPart (R : Read → Mode → ℝ) (W : Read → ℂ)
    (x : Source Mode) (a : Read) :
    readout R W x a = (∑ i, (W a * (R a i : ℂ)) * analyticCoordinate x i).re := by
  simp only [readout_apply, modeForm_apply, Complex.re_sum, Complex.mul_re, analyticCoordinate]

/-- The map is measurable for the Euclidean Borel spaces. -/
theorem readout_measurable (R : Read → Mode → ℝ) (W : Read → ℂ) :
    Measurable (readout R W) :=
  (readout R W).measurable

/-- The actual pushforward law is Gaussian, including singular linear maps. -/
theorem readout_gaussian (μ : Measure (Source Mode)) [IsGaussian μ]
    (R : Read → Mode → ℝ) (W : Read → ℂ) : IsGaussian (μ.map (readout R W)) :=
  isGaussian_map (readout R W)

/-- The actual readout is centered when all source coordinates are centered. -/
theorem readout_centered (μ : Measure (Source Mode)) [IsGaussian μ]
    (centered : ∀ i, (∫ x, x i ∂μ) = 0)
    (R : Read → Mode → ℝ) (W : Read → ℂ) (a : Read) :
    (∫ y, y a ∂(μ.map (readout R W))) = 0 := by
  rw [integral_map (f := fun y : EuclideanSpace ℝ Read => y a)
    (readout_measurable R W).aemeasurable
    (EuclideanSpace.proj a).continuous.aestronglyMeasurable]
  simp only [readout_apply]
  rw [integral_finset_sum _ (fun i _ => IsGaussian.integrable_dual μ _)]
  apply Finset.sum_eq_zero
  intro i _
  rw [show (fun x => modeForm (W a * (R a i : ℂ)) i x) =
    (fun x => (W a * (R a i : ℂ)).re * x (i, false) -
      (W a * (R a i : ℂ)).im * x (i, true)) from funext (modeForm_apply _ _)]
  have hi (b : Bool) : Integrable (fun x : Source Mode => x (i, b)) μ :=
    IsGaussian.integrable_dual μ (EuclideanSpace.proj (i, b))
  rw [integral_sub ((hi false).const_mul _) ((hi true).const_mul _)]
  simp [integral_const_mul, centered]

private theorem mode_covariance (μ : Measure (Source Mode)) [IsGaussian μ]
    {K : Mode → Mode → ℂ} (spectrum : HasProperSpectrum μ K)
    (c d : ℂ) (i j : Mode) :
    covariance (fun x => modeForm c i x) (fun x => modeForm d j x) μ =
      (c * K i j * conj d).re / 2 := by
  let xr : Source Mode → ℝ := fun x => c.re * x (i, false)
  let xi : Source Mode → ℝ := fun x => c.im * x (i, true)
  let yr : Source Mode → ℝ := fun x => d.re * x (j, false)
  let yi : Source Mode → ℝ := fun x => d.im * x (j, true)
  have coordLp (k : Mode × Bool) :
      MemLp (fun x : Source Mode => x k) 2 μ :=
    IsGaussian.memLp_dual μ (EuclideanSpace.proj k) 2 (by norm_num)
  have hxr : MemLp xr 2 μ := (coordLp (i, false)).const_mul _
  have hxi : MemLp xi 2 μ := (coordLp (i, true)).const_mul _
  have hyr : MemLp yr 2 μ := (coordLp (j, false)).const_mul _
  have hyi : MemLp yi 2 μ := (coordLp (j, true)).const_mul _
  calc
    covariance (fun x => modeForm c i x) (fun x => modeForm d j x) μ =
        covariance (xr - xi) (yr - yi) μ := by
      simp only [modeForm_apply, xr, xi, yr, yi]
      rfl
    _ = (covariance xr yr μ - covariance xr yi μ) -
        (covariance xi yr μ - covariance xi yi μ) := by
      rw [covariance_sub_left hxr hxi (hyr.sub hyi),
        covariance_sub_right hxr hyr hyi, covariance_sub_right hxi hyr hyi]
    _ = _ := by
      simp only [xr, xi, yr, yi, covariance_mul_left, covariance_mul_right,
        spectrum.real_real, spectrum.real_imag, spectrum.imag_real, spectrum.imag_imag,
        Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im]
      ring

/-- The actual covariance of the Gaussian pushforward is the covariance
expression in the previously checked complex readout algebra. -/
theorem readout_covariance (μ : Measure (Source Mode)) [IsGaussian μ]
    {K : Mode → Mode → ℂ} (spectrum : HasProperSpectrum μ K)
    (R : Read → Mode → ℝ) (W : Read → ℂ) (a b : Read) :
    covariance (fun y => y a) (fun y => y b) (μ.map (readout R W)) =
      QuasarCovariance.readCovariance R W K a b := by
  rw [covariance_map_fun (X := fun y : EuclideanSpace ℝ Read => y a)
    (Y := fun y : EuclideanSpace ℝ Read => y b)
    (EuclideanSpace.proj a).continuous.aestronglyMeasurable
    (EuclideanSpace.proj b).continuous.aestronglyMeasurable
    (readout_measurable R W).aemeasurable]
  simp only [readout_apply]
  rw [covariance_fun_sum_fun_sum
    (fun i => IsGaussian.memLp_dual μ (modeForm (W a * (R a i : ℂ)) i) 2 (by norm_num))
    (fun j => IsGaussian.memLp_dual μ (modeForm (W b * (R b j : ℂ)) j) 2 (by norm_num))]
  simp only [mode_covariance μ spectrum, QuasarCovariance.readCovariance,
    QuasarCovariance.quadratureMoment_proper, Complex.re_sum, Finset.sum_div]

/-- For two Gaussian sources satisfying the physical spectral blocks at two
helicities, all actual common-phase output covariance entries coincide.
The two helicity values can be +V and −V, or either compared with zero. -/
theorem readout_covariance_helicityIndependent (μ ν : Measure (Source Mode))
    [IsGaussian μ] [IsGaussian ν]
    (R : Read → Mode → ℝ) (gain : Read → ℝ) (w : ℂ)
    (base : Mode → Mode → ℂ) (helicityKernel : Mode → Mode → ℝ) (v v' : ℝ)
    (spectrum_μ : HasProperSpectrum μ
      (fun i j => base i j + Complex.I * (v * helicityKernel i j : ℝ)))
    (spectrum_ν : HasProperSpectrum ν
      (fun i j => base i j + Complex.I * (v' * helicityKernel i j : ℝ)))
    (a b : Read) :
    covariance (fun y => y a) (fun y => y b)
        (μ.map (readout R (fun a => w * (gain a : ℂ)))) =
      covariance (fun y => y a) (fun y => y b)
        (ν.map (readout R (fun a => w * (gain a : ℂ)))) := by
  rw [readout_covariance μ spectrum_μ, readout_covariance ν spectrum_ν]
  exact congrFun (congrFun
    (QuasarCovariance.readCovariance_helicityIndependentWithRealGains
      R gain w base helicityKernel v v') a) b

/-- The Comment's analytic plus/cross convention, with the same intensity
and arbitrary helicities in the two underlying Gaussian laws. -/
theorem readout_covariance_stokes (μ ν : Measure (Source (Fin 2)))
    [IsGaussian μ] [IsGaussian ν]
    (R : Read → Fin 2 → ℝ) (w : ℂ) (intensity v v' : ℝ)
    (spectrum_μ : HasProperSpectrum μ
      (QuasarCovariance.stokesCovariance intensity v))
    (spectrum_ν : HasProperSpectrum ν
      (QuasarCovariance.stokesCovariance intensity v'))
    (a b : Read) :
    covariance (fun y => y a) (fun y => y b) (μ.map (readout R (fun _ => w))) =
      covariance (fun y => y a) (fun y => y b) (ν.map (readout R (fun _ => w))) := by
  rw [readout_covariance μ spectrum_μ, readout_covariance ν spectrum_ν]
  exact congrFun (congrFun
    (QuasarCovariance.stokesCovariance_commonPhase R w intensity v v') a) b

/-- The actual output measures agree for any two helicities at fixed base
spectrum. The covariance hypotheses concern only the input spectral blocks. -/
theorem readout_law_helicityIndependent (μ ν : Measure (Source Mode))
    [IsGaussian μ] [IsGaussian ν]
    (R : Read → Mode → ℝ) (gain : Read → ℝ) (w : ℂ)
    (base : Mode → Mode → ℂ) (helicityKernel : Mode → Mode → ℝ) (v v' : ℝ)
    (centered_μ : ∀ i, (∫ x, x i ∂μ) = 0)
    (centered_ν : ∀ i, (∫ x, x i ∂ν) = 0)
    (spectrum_μ : HasProperSpectrum μ
      (fun i j => base i j + Complex.I * (v * helicityKernel i j : ℝ)))
    (spectrum_ν : HasProperSpectrum ν
      (fun i j => base i j + Complex.I * (v' * helicityKernel i j : ℝ))) :
    μ.map (readout R (fun a => w * (gain a : ℂ))) =
      ν.map (readout R (fun a => w * (gain a : ℂ))) := by
  let W (a : Read) : ℂ := w * (gain a : ℂ)
  letI : IsGaussian (μ.map (readout R W)) := readout_gaussian μ R W
  letI : IsGaussian (ν.map (readout R W)) := readout_gaussian ν R W
  exact QuasarGaussianLaw.centered_gaussian_eq_of_coordinateCovariances
    (μ.map (readout R W)) (ν.map (readout R W))
    (readout_centered μ centered_μ R W) (readout_centered ν centered_ν R W)
    (readout_covariance_helicityIndependent μ ν R gain w base helicityKernel v v'
      spectrum_μ spectrum_ν)

end QuasarGaussianLift

#print axioms QuasarGaussianLift.readout_eq_realPart
#print axioms QuasarGaussianLift.readout_measurable
#print axioms QuasarGaussianLift.readout_gaussian
#print axioms QuasarGaussianLift.readout_centered
#print axioms QuasarGaussianLift.readout_covariance
#print axioms QuasarGaussianLift.readout_covariance_helicityIndependent
#print axioms QuasarGaussianLift.readout_covariance_stokes
#print axioms QuasarGaussianLift.readout_law_helicityIndependent
