import Mathlib.Probability.Distributions.Gaussian.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Tactic.NormNum

/-!
# Finite real Gaussian measures are determined by coordinate moments

This uses mathlib's Gaussian-measure predicate. The result includes singular
covariances and makes no use of a density or of an inverse covariance.
-/

open MeasureTheory ProbabilityTheory NormedSpace
open scoped BigOperators ProbabilityTheory

namespace QuasarGaussianLaw

variable {Index : Type*} [Fintype Index]

private theorem linearForm_sum_coordinates
    (L : StrongDual ℝ (EuclideanSpace ℝ Index)) (x : EuclideanSpace ℝ Index) :
    L x = ∑ i, L (EuclideanSpace.basisFun Index ℝ i) * x i := by
  classical
  have hx : (∑ i, x i • EuclideanSpace.basisFun Index ℝ i) = x := by
    simpa using (EuclideanSpace.basisFun Index ℝ).sum_repr x
  calc
    L x = L (∑ i, x i • EuclideanSpace.basisFun Index ℝ i) := congrArg L hx.symm
    _ = ∑ i, L (EuclideanSpace.basisFun Index ℝ i) * x i := by
      simp [map_sum, mul_comm]

private theorem integral_linearForm_sum_coordinates
    (μ : Measure (EuclideanSpace ℝ Index)) [IsGaussian μ]
    (L : StrongDual ℝ (EuclideanSpace ℝ Index)) :
    (∫ x, L x ∂μ) =
      ∑ i, L (EuclideanSpace.basisFun Index ℝ i) * (∫ x, x i ∂μ) := by
  classical
  calc
    (∫ x, L x ∂μ) = ∫ x, ∑ i, L (EuclideanSpace.basisFun Index ℝ i) * x i ∂μ :=
      integral_congr_ae (Filter.Eventually.of_forall (linearForm_sum_coordinates L))
    _ = ∑ i, ∫ x, L (EuclideanSpace.basisFun Index ℝ i) * x i ∂μ :=
      integral_finset_sum _ (fun i _ =>
        (IsGaussian.integrable_dual μ (EuclideanSpace.proj i)).const_mul _)
    _ = _ := by simp only [integral_const_mul]

/-- Every one-dimensional linear projection has variance equal to the
quadratic form of the coordinate covariance matrix. -/
theorem variance_linearForm_eq_coordinateQuadratic
    (μ : Measure (EuclideanSpace ℝ Index)) [IsGaussian μ]
    (L : StrongDual ℝ (EuclideanSpace ℝ Index)) :
    variance (fun x => L x) μ =
      ∑ i, ∑ j, L (EuclideanSpace.basisFun Index ℝ i) *
        (L (EuclideanSpace.basisFun Index ℝ j) *
          covariance (fun x => x i) (fun x => x j) μ) := by
  classical
  let weight (i : Index) : ℝ := L (EuclideanSpace.basisFun Index ℝ i)
  have coordLp (i : Index) : MemLp (fun x : EuclideanSpace ℝ Index => x i) 2 μ :=
    IsGaussian.memLp_dual μ (EuclideanSpace.proj i) 2 (by norm_num)
  calc
    variance (fun x => L x) μ = variance (fun x => ∑ i, weight i * x i) μ :=
      congrArg (fun g => variance g μ) (funext (linearForm_sum_coordinates L))
    _ = ∑ i, ∑ j, covariance (fun x => weight i * x i) (fun x => weight j * x j) μ :=
      variance_fun_sum (fun i => (coordLp i).const_mul (weight i))
    _ = _ := by
      apply Finset.sum_congr rfl
      intro i _
      apply Finset.sum_congr rfl
      intro j _
      rw [covariance_mul_left, covariance_mul_right]

/-- A Gaussian law on a finite real Euclidean coordinate space is determined
by its coordinate expectations and covariances. -/
theorem gaussian_eq_of_coordinateMoments
    (μ ν : Measure (EuclideanSpace ℝ Index)) [IsGaussian μ] [IsGaussian ν]
    (mean_eq : ∀ i, (∫ x, x i ∂μ) = ∫ x, x i ∂ν)
    (covariance_eq : ∀ i j,
      covariance (fun x => x i) (fun x => x j) μ =
        covariance (fun x => x i) (fun x => x j) ν) :
    μ = ν := by
  apply Measure.ext_of_charFunDual
  funext L
  rw [charFunDual_eq_charFun_map_one, charFunDual_eq_charFun_map_one,
    IsGaussian.map_eq_gaussianReal (μ := μ), IsGaussian.map_eq_gaussianReal (μ := ν),
    integral_linearForm_sum_coordinates, integral_linearForm_sum_coordinates,
    variance_linearForm_eq_coordinateQuadratic, variance_linearForm_eq_coordinateQuadratic]
  simp only [mean_eq, covariance_eq]

/-- Centered real Gaussian laws with the same coordinate covariance are
equal as measures. There is no positive-definiteness assumption. -/
theorem centered_gaussian_eq_of_coordinateCovariances
    (μ ν : Measure (EuclideanSpace ℝ Index)) [IsGaussian μ] [IsGaussian ν]
    (centered_μ : ∀ i, (∫ x, x i ∂μ) = 0)
    (centered_ν : ∀ i, (∫ x, x i ∂ν) = 0)
    (covariance_eq : ∀ i j,
      covariance (fun x => x i) (fun x => x j) μ =
        covariance (fun x => x i) (fun x => x j) ν) :
    μ = ν :=
  gaussian_eq_of_coordinateMoments μ ν
    (fun i => (centered_μ i).trans (centered_ν i).symm) covariance_eq

/-- A centered Gaussian with zero coordinate covariance is the Dirac law
at the origin. This includes the fully degenerate case. -/
theorem centered_gaussian_eq_dirac_of_zeroCovariance
    (μ : Measure (EuclideanSpace ℝ Index)) [IsGaussian μ]
    (centered : ∀ i, (∫ x, x i ∂μ) = 0)
    (zeroCovariance : ∀ i j, covariance (fun x => x i) (fun x => x j) μ = 0) :
    μ = Measure.dirac (0 : EuclideanSpace ℝ Index) := by
  apply centered_gaussian_eq_of_coordinateCovariances μ _ centered
  · intro i
    simp [integral_dirac]
  · intro i j
    rw [zeroCovariance]
    simp [covariance, integral_dirac]

end QuasarGaussianLaw

#print axioms QuasarGaussianLaw.variance_linearForm_eq_coordinateQuadratic
#print axioms QuasarGaussianLaw.gaussian_eq_of_coordinateMoments
#print axioms QuasarGaussianLaw.centered_gaussian_eq_of_coordinateCovariances
#print axioms QuasarGaussianLaw.centered_gaussian_eq_dirac_of_zeroCovariance
