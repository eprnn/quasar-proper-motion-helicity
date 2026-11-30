import GaussianLaw
import QuasarCovariance

/-! Applying Gaussian extensionality to the existing common-filter covariance. -/

open MeasureTheory ProbabilityTheory
open QuasarCovariance QuasarGaussianLaw

namespace QuasarReadoutLaw

/-- Actual centered Gaussian output laws agree whenever their coordinate covariances
are represented by the common-phase real-response kernel at the two helicities. -/
theorem same_law_of_common_phase_with_real_gains
    {Mode Read : Type*} [Fintype Mode] [Fintype Read]
    (μ ν : Measure (EuclideanSpace ℝ Read)) [IsGaussian μ] [IsGaussian ν]
    (response : Read → Mode → ℝ) (gain : Read → ℝ) (w : ℂ)
    (base : Mode → Mode → ℂ) (helicityKernel : Mode → Mode → ℝ) (v v' : ℝ)
    (mean_μ : ∀ i, (∫ x, x i ∂μ) = 0)
    (mean_ν : ∀ i, (∫ x, x i ∂ν) = 0)
    (cov_μ : ∀ i j, covariance (fun x => x i) (fun x => x j) μ =
      readCovariance response (fun a => w * (gain a : ℂ))
        (fun k l => base k l + Complex.I * (v * helicityKernel k l : ℝ)) i j)
    (cov_ν : ∀ i j, covariance (fun x => x i) (fun x => x j) ν =
      readCovariance response (fun a => w * (gain a : ℂ))
        (fun k l => base k l + Complex.I * (v' * helicityKernel k l : ℝ)) i j) :
    μ = ν := by
  apply centered_gaussian_eq_of_coordinateCovariances μ ν mean_μ mean_ν
  intro i j
  rw [cov_μ, cov_ν, readCovariance_helicityIndependentWithRealGains
    response gain w base helicityKernel v v']

/-- The same implication using the Comment's plus/cross Stokes covariance. -/
theorem same_law_of_common_phase_stokes
    {Read : Type*} [Fintype Read]
    (μ ν : Measure (EuclideanSpace ℝ Read)) [IsGaussian μ] [IsGaussian ν]
    (response : Read → Fin 2 → ℝ) (w : ℂ) (intensity v v' : ℝ)
    (mean_μ : ∀ i, (∫ x, x i ∂μ) = 0)
    (mean_ν : ∀ i, (∫ x, x i ∂ν) = 0)
    (cov_μ : ∀ i j, covariance (fun x => x i) (fun x => x j) μ =
      readCovariance response (fun _ => w) (stokesCovariance intensity v) i j)
    (cov_ν : ∀ i j, covariance (fun x => x i) (fun x => x j) ν =
      readCovariance response (fun _ => w) (stokesCovariance intensity v') i j) :
    μ = ν := by
  apply centered_gaussian_eq_of_coordinateCovariances μ ν mean_μ mean_ν
  intro i j
  rw [cov_μ, cov_ν, stokesCovariance_commonPhase response w intensity v v']

end QuasarReadoutLaw

#print axioms QuasarReadoutLaw.same_law_of_common_phase_with_real_gains
#print axioms QuasarReadoutLaw.same_law_of_common_phase_stokes
