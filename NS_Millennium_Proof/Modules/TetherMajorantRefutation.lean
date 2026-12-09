/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
-/
import Mathlib
import NS_Millennium_Proof.Modules.TetheredLyapunov

/-!
# The tethered majorant inequality (TM) is false

`TetherMajorantInequality ν C κ''` asks, along every classical solution, for a differentiable
`M(t) ≥ ‖ω(t, ·)‖` with `M' ≤ C M² − κ'' M³`. For `κ'' > 0` this is false, for every `ν` and
every `C`.

Counterexample: the exact shear flow `u(t, x) = a(t) sin(2π x₂) e₁`, `a(t) = A e^{−4π²νt}`,
`p = 0`. Its convective term vanishes and `∂ₜu = νΔu`, so it is a classical solution
(`shear_isClassicalSolutionOn`). At `x = 0`, `‖ω(t, 0)‖ = 2π a(t)` (`norm_vorticity_shear`).
If `M ≥ L > 2|C|/κ''` on `[0, 1)` then `M' ≤ −(κ''/2) M³`, so `(M²)⁻¹` grows at rate at least
`κ''` and `M(1/2)² < 2/κ''`. For `A` large, `L = 2π A e^{−4π²|ν|}` makes `L² > 2/κ''`, which
contradicts `M(1/2) ≥ L` (`not_tetherMajorantInequality`).

Indexing: `e 0` is `e₁` and the coordinate `L1 x = x 1` is `x₂`.
-/

open Set Real
open NavierStokes3D TetheredLyapunov

namespace TetherMajorantRefutation

noncomputable section

/-- The coordinate `x₂` (index `1`). -/
def L1 : T3 →L[ℝ] ℝ := EuclideanSpace.proj (1 : Fin 3)

theorem L1_e0 : L1 (e 0) = 0 := by
  first | simp [L1, e] | simp [L1, e, PiLp.single_apply]

theorem L1_e1 : L1 (e 1) = 1 := by
  first | simp [L1, e] | simp [L1, e, PiLp.single_apply]

theorem L1_e2 : L1 (e 2) = 0 := by
  first | simp [L1, e] | simp [L1, e, PiLp.single_apply]

/-- `S c x = c sin(2π x₂) e₁`. -/
def S (c : ℝ) (x : T3) : EuclideanSpace ℝ (Fin 3) := (c * Real.sin (2 * π * L1 x)) • e 0

/-- `Cs c x = c cos(2π x₂) e₁`. -/
def Cs (c : ℝ) (x : T3) : EuclideanSpace ℝ (Fin 3) := (c * Real.cos (2 * π * L1 x)) • e 0

theorem hasFDerivAt_arg (x : T3) :
    HasFDerivAt (fun y : T3 => 2 * π * L1 y) ((2 * π) • L1) x :=
  HasFDerivAt.const_mul (L1.hasFDerivAt) (2 * π)

theorem fderiv_S (c : ℝ) (x v : T3) :
    fderiv ℝ (S c) x v = (c * (2 * π * L1 v) * Real.cos (2 * π * L1 x)) • e 0 := by
  have h := HasFDerivAt.smul_const
    (HasFDerivAt.const_mul (HasFDerivAt.sin (hasFDerivAt_arg x)) c) (e 0)
  have hS : S c = fun y => (c * Real.sin (2 * π * L1 y)) • e 0 := rfl
  rw [hS, h.fderiv]
  simp only [ContinuousLinearMap.smulRight_apply, ContinuousLinearMap.smul_apply, smul_eq_mul]
  congr 1
  ring

theorem fderiv_Cs (c : ℝ) (x v : T3) :
    fderiv ℝ (Cs c) x v = (-(c * (2 * π * L1 v)) * Real.sin (2 * π * L1 x)) • e 0 := by
  have h := HasFDerivAt.smul_const
    (HasFDerivAt.const_mul (HasFDerivAt.cos (hasFDerivAt_arg x)) c) (e 0)
  have hC : Cs c = fun y => (c * Real.cos (2 * π * L1 y)) • e 0 := rfl
  rw [hC, h.fderiv]
  simp only [ContinuousLinearMap.smulRight_apply, ContinuousLinearMap.smul_apply, smul_eq_mul]
  congr 1
  ring

theorem partialDeriv_S (c : ℝ) (i : Fin 3) :
    partialDeriv i (S c) = Cs (c * (2 * π * L1 (e i))) := by
  funext x
  simp only [partialDeriv, fderiv_S, Cs]

theorem partialDeriv_Cs (c : ℝ) (i : Fin 3) :
    partialDeriv i (Cs c) = S (-(c * (2 * π * L1 (e i)))) := by
  funext x
  simp only [partialDeriv, fderiv_Cs, S]

theorem contDiff_S (c : ℝ) : ContDiff ℝ ⊤ (S c) := by
  have h : S c = fun y => (c * Real.sin (2 * π * L1 y)) • e 0 := rfl
  rw [h]
  first
    | exact ContDiff.smul (contDiff_const.mul
        (Real.contDiff_sin.comp (contDiff_const.mul L1.contDiff))) contDiff_const
    | fun_prop

theorem isPeriodic_S (c : ℝ) : IsPeriodic (S c) := by
  intro x k
  have hL : L1 (x + ∑ i, (k i : ℝ) • e i) = L1 x + (k 1 : ℝ) := by
    simp [map_add, map_sum, map_smul, Fin.sum_univ_three, L1_e0, L1_e1, L1_e2]
  simp only [S, hL]
  rw [show 2 * π * (L1 x + (k 1 : ℝ)) = 2 * π * L1 x + (k 1 : ℤ) * (2 * π) by push_cast; ring,
    Real.sin_add_int_mul_two_pi]

theorem div_S (c : ℝ) (x : T3) : div (S c) x = 0 := by
  simp only [div, partialDeriv_S, Cs, Fin.sum_univ_three, L1_e0, L1_e1, L1_e2]
  simp [e]

theorem convective_S (c : ℝ) (x : T3) : convective (S c) (S c) x = 0 := by
  simp only [convective, fderiv_S]
  have : L1 (S c x) = 0 := by simp [S, map_smul, L1_e0]
  simp [this]

theorem laplacian_S (c : ℝ) (x : T3) :
    laplacian (S c) x = (-(4 * π ^ 2 * c) * Real.sin (2 * π * L1 x)) • e 0 := by
  simp only [laplacian, partialDeriv_S, partialDeriv_Cs, Fin.sum_univ_three, S,
    L1_e0, L1_e1, L1_e2]
  simp only [mul_zero, zero_mul, neg_zero, zero_smul, zero_add, add_zero, mul_one]
  congr 1
  ring

theorem vorticity_S_zero (c : ℝ) : vorticity (S c) 0 = (-(2 * π * c)) • e 2 := by
  simp only [vorticity, curl, partialDeriv_S, Cs, L1_e0, L1_e1, L1_e2, map_zero, mul_zero,
    Real.cos_zero, mul_one, zero_smul]
  simp [e]
  all_goals first
    | ring
    | (left; ring)
    | (congr 1; ring)
    | (ext j; fin_cases j <;> simp [e] <;> ring)

theorem norm_vorticity_S_zero (c : ℝ) : ‖vorticity (S c) 0‖ = 2 * π * |c| := by
  rw [vorticity_S_zero, norm_smul]
  have he : ‖e 2‖ = 1 := by
    first | simp [e] | simp [e, EuclideanSpace.norm_single]
  rw [he, mul_one, Real.norm_eq_abs, abs_neg, abs_mul, abs_of_pos (by positivity : (0:ℝ) < 2 * π)]

/-- Amplitude `a(t) = A e^{−4π²νt}`. -/
def amp (ν A t : ℝ) : ℝ := A * Real.exp (-(4 * π ^ 2 * ν) * t)

theorem hasDerivAt_amp (ν A t : ℝ) :
    HasDerivAt (amp ν A) (-(4 * π ^ 2 * ν) * amp ν A t) t := by
  have h := HasDerivAt.const_mul A
    (HasDerivAt.exp (HasDerivAt.const_mul (-(4 * π ^ 2 * ν)) (hasDerivAt_id' t)))
  show HasDerivAt (fun s => A * Real.exp (-(4 * π ^ 2 * ν) * s))
    (-(4 * π ^ 2 * ν) * (A * Real.exp (-(4 * π ^ 2 * ν) * t))) t
  convert h using 1
  ring

/-- The shear solution `u(t) = S (a(t))`. -/
def shear (ν A : ℝ) : TimeDependentVelocity := fun t => S (amp ν A t)

theorem shear_isClassicalSolutionOn (ν A T : ℝ) :
    IsClassicalSolutionOn ν (shear ν A) (fun _ _ => 0) T := by
  refine ⟨fun t _ => ⟨contDiff_S _, isPeriodic_S _, div_S _⟩, fun t _ x => ?_, fun x => ?_⟩
  · have hgrad : NavierStokes3D.gradient (fun _ : T3 => (0 : ℝ)) x = 0 := by
      simp [NavierStokes3D.gradient]
    simp only [shear]
    rw [laplacian_S, convective_S, hgrad]
    have h := HasDerivAt.smul_const
      (HasDerivAt.mul_const (hasDerivAt_amp ν A t) (Real.sin (2 * π * L1 x))) (e 0)
    have hf : (fun s => S (amp ν A s) x) =
        fun s => (amp ν A s * Real.sin (2 * π * L1 x)) • e 0 := rfl
    rw [hf]
    convert h using 1
    rw [sub_zero, sub_zero, smul_smul]
    congr 1
    ring
  · have hf : (fun s => shear ν A s x) =
        fun s => (amp ν A s * Real.sin (2 * π * L1 x)) • e 0 := rfl
    rw [hf]
    exact ((((hasDerivAt_amp ν A _).continuousAt).continuousWithinAt).mul
      continuousWithinAt_const).smul continuousWithinAt_const

theorem admissible_shear (ν A : ℝ) : IsAdmissibleData (shear ν A 0) :=
  ⟨contDiff_S _, div_S _, isPeriodic_S _⟩

/-- **(TM) is false** for every `ν`, every `C` and every `κ'' > 0`. -/
theorem not_tetherMajorantInequality (ν C κ'' : ℝ) (hκ : 0 < κ'') :
    ¬ TetherMajorantInequality ν C κ'' := by
  intro hTM
  set m : ℝ := Real.exp (-(4 * π ^ 2 * |ν|)) with hm
  have hm0 : 0 < m := Real.exp_pos _
  set L : ℝ := 2 * |C| / κ'' + 2 / κ'' + 1 with hL
  have hCk : 0 ≤ 2 * |C| / κ'' := by positivity
  have h2k : 0 < 2 / κ'' := by positivity
  have hL1 : 1 ≤ L := by linarith
  have hLC : 2 * |C| / κ'' < L := by linarith
  have hL2 : 2 / κ'' < L := by linarith
  have hpi : 0 < 2 * π * m := by positivity
  set A : ℝ := L / (2 * π * m) with hA
  have hA0 : 0 < A := by positivity
  have hAm : 2 * π * (A * m) = L := by
    rw [hA]
    first | (field_simp; ring) | field_simp
  obtain ⟨M, M', hM, hω⟩ :=
    hTM (shear ν A 0) (admissible_shear ν A) 1 one_pos (shear ν A) (fun _ _ => 0) rfl
      (shear_isClassicalSolutionOn ν A 1)
  -- lower bound `M t ≥ L` on `[0, 1)`
  have hlow : ∀ t ∈ Ico (0 : ℝ) 1, L ≤ M t := by
    intro t ht
    have h1 := hω t ht 0
    have hv : ‖vorticity (shear ν A t) 0‖ = 2 * π * |amp ν A t| := norm_vorticity_S_zero _
    have hexp : m ≤ Real.exp (-(4 * π ^ 2 * ν) * t) := by
      rw [hm]
      apply Real.exp_le_exp.mpr
      have hνt : ν * t ≤ |ν| := by
        nlinarith [mul_nonneg (sub_nonneg.mpr (le_abs_self ν)) ht.1,
          mul_nonneg (abs_nonneg ν) (sub_nonneg.mpr ht.2.le)]
      have hpi2 : 0 ≤ 4 * π ^ 2 := by positivity
      nlinarith [mul_le_mul_of_nonneg_left hνt hpi2]
    have hamp : A * m ≤ amp ν A t := by
      simp only [amp]; exact mul_le_mul_of_nonneg_left hexp hA0.le
    have hamp0 : 0 ≤ amp ν A t := le_trans (by positivity) hamp
    rw [hv, abs_of_nonneg hamp0] at h1
    have : L ≤ 2 * π * amp ν A t := by
      rw [← hAm]; exact mul_le_mul_of_nonneg_left hamp (by positivity)
    linarith
  -- `H t = (M t * M t)⁻¹ - κ'' t` is monotone on `[0, 1/2]`
  have hpos : ∀ t ∈ Ico (0 : ℝ) 1, 0 < M t := fun t ht => by linarith [hlow t ht]
  have hD : ∀ t ∈ Ico (0 : ℝ) 1, HasDerivAt (fun s => (M s * M s)⁻¹ - κ'' * s)
      (-(M' t * M t + M t * M' t) / (M t * M t) ^ 2 - κ'' * 1) t := by
    intro t ht
    have hMt := (hM t ht).1
    exact HasDerivAt.sub (HasDerivAt.inv (HasDerivAt.mul hMt hMt)
      (mul_pos (hpos t ht) (hpos t ht)).ne') (HasDerivAt.const_mul κ'' (hasDerivAt_id' t))
  have hderiv_nonneg : ∀ t ∈ Ico (0 : ℝ) 1,
      0 ≤ -(M' t * M t + M t * M' t) / (M t * M t) ^ 2 - κ'' * 1 := by
    intro t ht
    have hMt := hpos t ht
    have hLt := hlow t ht
    have hineq := (hM t ht).2
    -- `C M² ≤ (κ''/2) M³`
    have hCabs : C ≤ |C| := le_abs_self C
    have hCM : |C| ≤ κ'' / 2 * M t := by
      have : 2 * |C| < L * κ'' := by
        have := (div_lt_iff₀ hκ).mp hLC; linarith
      nlinarith [mul_le_mul_of_nonneg_left hLt hκ.le]
    have hM2 : 0 < M t ^ 2 := by positivity
    have hbound : M' t ≤ -(κ'' / 2) * M t ^ 3 := by
      have : C * M t ^ 2 ≤ κ'' / 2 * M t * M t ^ 2 :=
        mul_le_mul_of_nonneg_right (hCabs.trans hCM) hM2.le
      nlinarith
    have hq : 0 < (M t * M t) ^ 2 := by positivity
    rw [sub_nonneg, mul_one, le_div_iff₀ hq]
    nlinarith [mul_le_mul_of_nonneg_left hbound hMt.le]
  have hmono : MonotoneOn (fun s => (M s * M s)⁻¹ - κ'' * s) (Icc 0 (1 / 2)) := by
    have hsub : Icc (0 : ℝ) (1 / 2) ⊆ Ico 0 1 := fun s hs => ⟨hs.1, by linarith [hs.2]⟩
    apply monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 (1 / 2))
      (f' := fun t => -(M' t * M t + M t * M' t) / (M t * M t) ^ 2 - κ'' * 1)
    · exact fun s hs => (hD s (hsub hs)).continuousAt.continuousWithinAt
    · intro s hs
      rw [interior_Icc] at hs
      exact (hD s (hsub (Ioo_subset_Icc_self hs))).hasDerivWithinAt
    · intro s hs
      rw [interior_Icc] at hs
      exact hderiv_nonneg s (hsub (Ioo_subset_Icc_self hs))
  have hh := hmono (left_mem_Icc.mpr (by norm_num)) (right_mem_Icc.mpr (by norm_num))
    (by norm_num : (0 : ℝ) ≤ 1 / 2)
  have hh2 : (M 0 * M 0)⁻¹ - κ'' * 0 ≤ (M (1 / 2) * M (1 / 2))⁻¹ - κ'' * (1 / 2) := hh
  have h0 : 0 < (M 0 * M 0)⁻¹ := by
    have := hpos 0 ⟨le_rfl, one_pos⟩; positivity
  have hhalf : (1 / 2 : ℝ) ∈ Ico (0 : ℝ) 1 := ⟨by norm_num, by norm_num⟩
  set y := M (1 / 2) * M (1 / 2) with hy
  have hy0 : 0 < y := mul_pos (hpos _ hhalf) (hpos _ hhalf)
  have hyinv : κ'' / 2 < y⁻¹ := by linarith
  have hlt : κ'' / 2 * y < 1 := by
    have := mul_lt_mul_of_pos_right hyinv hy0
    rwa [inv_mul_cancel₀ hy0.ne'] at this
  have hyL : L * L ≤ y := by
    have := hlow _ hhalf
    exact mul_le_mul this this (by linarith) (by linarith)
  have hkL : 2 < L * κ'' := by have := (div_lt_iff₀ hκ).mp hL2; linarith
  have hLL : L ≤ L * L := by nlinarith
  nlinarith [mul_le_mul_of_nonneg_left hyL hκ.le, mul_le_mul_of_nonneg_left hLL hκ.le]

#print axioms not_tetherMajorantInequality

end

end TetherMajorantRefutation
