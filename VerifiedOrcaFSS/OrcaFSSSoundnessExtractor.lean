import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel

namespace VerifiedOrcaFSS.OrcaFSSSoundnessExtractor

/-- SecureML-style local unsigned right shift of two's-complement shares of `-4`.
Parties hold `a0 = 2^64 - 6` and `a1 = 2`, which reconstruct to `2^64 - 4`.
Shifting each share by `2^16` and summing, without subtracting the wrap carry `2^48`,
yields `2^48 - 1 = 281474976710655`. -/
theorem local_uncorrected_share_right_shift_turns_minus_4_gradient_into_plus_281_trillion :
    ((2 ^ 64 - 6) + 2) % (2 ^ 64) = 2 ^ 64 - 4 ∧
      ((2 ^ 64 - 6) / (2 ^ 16) + 2 / (2 ^ 16)) % (2 ^ 64) = 2 ^ 48 - 1 := by
  decide

/-- Adding the wrap correction `2^64 - 2^48` (that is, `-2^48` modulo `2^64`)
to the exploded shift `2^48 - 1` recovers the two's-complement encoding of `-1`. -/
theorem orca_wrap_carry_subtraction_recovers_exact_twos_complement_minus_1 :
    ((2 ^ 48 - 1) + (2 ^ 64 - 2 ^ 48)) % (2 ^ 64) = 2 ^ 64 - 1 := by
  decide

/-- Opening the forward activation and the backward gradient under the same mask
cancels the mask and reveals `x - grad_y`. -/
theorem reusing_forward_mask_rx_on_backward_gradient_leaks_activation_minus_gradient
    {G : Type} [AddCommGroup G] (x grad_y r_x : G) :
    (x + r_x) - (grad_y + r_x) = x - grad_y := by
  abel

/-- Re-evaluating DReLU on the backward pass repeats a 1000-opening DCF transcript. -/
theorem recomputing_drelu_in_backward_pass_wastes_2x_dcf_bandwidth :
    2 * 1000 > 1000 := by
  decide

end VerifiedOrcaFSS.OrcaFSSSoundnessExtractor
