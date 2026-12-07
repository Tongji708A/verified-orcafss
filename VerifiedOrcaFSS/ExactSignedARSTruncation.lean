import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedOrcaFSS.ExactSignedARSTruncation

/-- Exact signed arithmetic right shift by a positive scale `S = 2 ^ s`.
For `S > 0`, Lean's Euclidean division `x / S` is floor division. -/
def arsExact (x S : ℤ) : ℤ :=
  x / S

theorem euclidean_div_by_positive_scale_satisfies_exact_floor_bounds
    (S x : ℤ) (hS : (0 : ℤ) < S) :
    S * (x / S) ≤ x ∧ x < S * (x / S + 1) := by
  have h1 := Int.mul_ediv_add_emod x S
  have h2 := Int.emod_nonneg x (by omega : S ≠ 0)
  have h3 := Int.emod_lt_of_pos x hS
  constructor <;> linarith

theorem negative_small_gradient_preserved_with_negative_sign_not_positive_wrap :
    ((-65536 : ℤ) / 65536 = -1) ∧ ((-4 : ℤ) / 65536 = -1) := by
  decide

theorem exact_ars_monotonic_for_all_signed_gradients
    (S x1 x2 : ℤ) (hS : (0 : ℤ) < S) (hle : x1 ≤ x2) :
    x1 / S ≤ x2 / S :=
  Int.ediv_le_ediv hS hle

theorem sgd_descent_step_reduces_positive_parameter_on_positive_gradient
    (w step : ℤ) (hstep : (0 : ℤ) < step) :
    w - step < (w : ℤ) := by
  omega

theorem two_complement_bias_lift_maps_signed_range_to_unsigned_nonneg
    (H x : ℤ) (h : -H ≤ x ∧ x < H) :
    0 ≤ x + H ∧ x + H < 2 * H := by
  omega

end VerifiedOrcaFSS.ExactSignedARSTruncation
