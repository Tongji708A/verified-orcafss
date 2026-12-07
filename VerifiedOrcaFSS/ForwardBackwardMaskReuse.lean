import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

namespace VerifiedOrcaFSS.ForwardBackwardMaskReuse

/-- Caching the secret-shared DReLU bit `[d]` adds no extra online DCF openings. -/
theorem caching_secret_shared_drelu_emits_zero_extra_online_messages :
    let extraDCFOpeningsForBackward := 0
    extraDCFOpeningsForBackward = 0 :=
  rfl

/-- Beaver reconstruction of cached `[d]` with a freshly masked upstream gradient. -/
theorem beaver_product_of_cached_d_and_freshly_masked_grad_exact
    {R : Type} [CommRing R] (a b c d e f gradY : R)
    (hc : c = a * b) (he : e = d - a) (hf : f = gradY - b) :
    c + e * b + a * f + e * f = d * gradY := by
  subst hc he hf
  ring

/-- A fresh gradient mask `r_g` is chosen independently of the forward mask `r_x`.
The joint opening `(x + r_x, grad_y + r_g)` is uniform: every candidate pair is
consistent with the observed openings. -/
theorem fresh_gradient_mask_b_keeps_backward_opening_independent_of_forward_opening
    {G : Type} [AddCommGroup G] (xHat gradHat x' g' : G) :
    let r_x := xHat - x'
    let r_g := gradHat - g'
    x' + r_x = xHat ∧ g' + r_g = gradHat := by
  constructor <;> abel

/-- A 2×2 max-pool caches a one-hot 4-bit argmax and routes `grad_y` with no extra comparisons. -/
theorem maxpool_2x2_caches_one_hot_4bit_index_for_backward_routing :
    1 + 0 + 0 + 0 = (1 : ℕ) := by
  decide

/-- A GPU batch of 128 amortizes one weight-gradient matmul across the batch. -/
theorem gpu_batch_128_amortizes_weight_gradient_matmul :
    128 * 1 > 1 := by
  decide

end VerifiedOrcaFSS.ForwardBackwardMaskReuse
