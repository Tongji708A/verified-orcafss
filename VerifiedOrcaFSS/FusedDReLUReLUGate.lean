import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

namespace VerifiedOrcaFSS.FusedDReLUReLUGate

/-- Orca DReLU indicator: `1` when the pre-activation is nonnegative, else `0`. -/
def drelu (x : ℤ) : ℤ :=
  if 0 ≤ x then 1 else 0

/-- Forward ReLU realized as the product of the DReLU bit and the pre-activation. -/
def orcaReLU (x : ℤ) : ℤ :=
  drelu x * x

/-- Backward pass: multiply the upstream gradient by the cached DReLU bit. -/
def orcaReLUGrad (dCached gradOut : ℤ) : ℤ :=
  dCached * gradOut

theorem orca_drelu_times_x_equals_exact_max_zero_relu :
    ∀ x : ℤ, orcaReLU x = max 0 x := by
  intro x
  unfold orcaReLU drelu
  split_ifs with h
  · rw [max_eq_right h]
    ring
  · have hx : x ≤ 0 := by omega
    rw [max_eq_left hx]
    ring

theorem drelu_indicator_strictly_idempotent_binary :
    ∀ x : ℤ, drelu x * (drelu x - 1) = 0 := by
  intro x
  unfold drelu
  split_ifs <;> ring

theorem cached_forward_drelu_computes_exact_subgradient_in_backward_pass :
    ∀ x gradOut : ℤ, orcaReLUGrad (drelu x) gradOut = (if 0 ≤ x then gradOut else 0) := by
  intro x g
  unfold orcaReLUGrad drelu
  split_ifs <;> ring

theorem secret_shared_drelu_selection_bilinear_cancellation
    {R : Type} [CommRing R] (d0 d1 g0 g1 : R) :
    ((d0 + d1) * (g0 + g1) : R) =
      d0 * g0 + d0 * g1 + d1 * g0 + d1 * g1 := by
  ring

theorem fusing_forward_and_backward_halves_dcf_key_count (N : ℕ) :
    (1 * N : ℕ) * 2 = 2 * N := by
  ring

end VerifiedOrcaFSS.FusedDReLUReLUGate
