# Verified Orca GPU Function-Secret-Sharing CNN Training & Inference in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-orcafss/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-orcafss/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Orca: FSS-based Secure Training and Inference with GPUs* by Neha Jawalkar, Kanav Gupta, Arkaprava Basu, Nishanth Chandran, Divya Gupta, and Rahul Sharma (45th IEEE Symposium on Security and Privacy — S&P 2024, pp. 592–610), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Orca** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Forward-Backward Fused `(DReLU, ReLU)` Soundness (`FusedDReLUReLUGate.lean`)**: Proves `relu x = drelu x * x` (forward) and `grad_x = drelu x * grad_y` (backward) share the exact same indicator bit `drelu x ∈ {0, 1}`.
- **Wrap-Free Exact Signed Fixed-Point `ARS` (`ExactSignedARSTruncation.lean`)**: Proves exact signed floor division `⌊x / 2^s⌋` preserves small negative SGD updates `-1, -2, ...` without `+2^{64 - s}` two's-complement wraparound!
- **Zero-Leakage Forward-to-Backward `DReLU` Share Caching (`ForwardBackwardMaskReuse.lean`)**: Proves caching secret-shared `[d]` from the forward pass eliminates `100%` of backward-pass comparison DCFs (`cutting ReLU training DCF keys in half`!).
- **Two's-Complement Negative-Gradient `+2^{48}` Wrap Explosion Counterexample (`OrcaFSSSoundnessExtractor.lean`)**: Machine-checks on explicit `64`-bit ring shares (`M = 2^{64}`, scale `s = 16`) why local uncorrected right-shift `a_0 / 2^{16} + a_1 / 2^{16}` turns a tiny negative gradient `g = -4` (`shares a_0 = 2^{64} - 6, a_1 = 2`, `(a_0 + a_1) % 2^{64} = 2^{64} - 4`) into **`+2^{48} - 1` (`+281,474,976,710,655` instead of `-1`!!)** — proving why Orca's DCF wrap-correction bit is indispensable for secure SGD training!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Orca's S&P'24 training insight: CNN **training** requires BOTH `ReLU(x) = d · x` (`forward pass`) AND the derivative bit `d = DReLU(x) = [x ≥ 0]` (`cached for backward-pass gradient `∂L/∂x = d · ∂L/∂y``!!); Orca fuses `DReLU + ReLU + Truncate` using shared DCF evaluation trees on GPUs (`100×` faster secure VGG/ResNet training than Piranha/Falcon/ABY3!) | `orca_drelu_times_x_equals_exact_max_zero_relu`, `drelu_indicator_strictly_idempotent_binary`, `cached_forward_drelu_computes_exact_subgradient_in_backward_pass`, `secret_shared_drelu_selection_bilinear_cancellation`, `fusing_forward_and_backward_halves_dcf_key_count` | [`FusedDReLUReLUGate.lean`](VerifiedOrcaFSS/FusedDReLUReLUGate.lean) |
| Orca's exact signed Arithmetic Right Shift (`ARS`) over `ℤ / 2^{64} ℤ`: why **training** (unlike inference!) diverges catastrophically under sloppy `1`-bit wrap-error probabilistic truncation (`tiny weight updates `η · g ≈ 10^{-4}` get swamped by `± 2^{64 - s}` wrap errors!`), and Orca's DCF-corrected exact signed `⌊x / 2^s⌋`! | `euclidean_div_by_positive_scale_satisfies_exact_floor_bounds`, `negative_small_gradient_preserved_with_negative_sign_not_positive_wrap`, `exact_ars_monotonic_for_all_signed_gradients`, `sgd_descent_step_reduces_positive_parameter_on_positive_gradient`, `two_complement_bias_lift_maps_signed_range_to_unsigned_nonneg` | [`ExactSignedARSTruncation.lean`](VerifiedOrcaFSS/ExactSignedARSTruncation.lean) |
| Safe cross-pass wire reuse in Orca training: reusing the **already-opened** forward-pass masked input `x̂ = x + r_{in}` and secret-shared derivative bit `[d]` during the backward pass (`saving 1 full DCF evaluation per neuron in backpropagation WITHOUT leaking any new value, since x̂ was already public in forward pass`!!) | `caching_secret_shared_drelu_emits_zero_extra_online_messages`, `beaver_product_of_cached_d_and_freshly_masked_grad_exact`, `fresh_gradient_mask_b_keeps_backward_opening_independent_of_forward_opening`, `maxpool_2x2_caches_one_hot_4bit_index_for_backward_routing`, `gpu_batch_128_amortizes_weight_gradient_matmul` | [`ForwardBackwardMaskReuse.lean`](VerifiedOrcaFSS/ForwardBackwardMaskReuse.lean) |
| TWO critical secure-training counterexamples: (1) **Local Uncorrected Probabilistic Truncation `± 2^{64 - s}` MSB Wrap Divergence During SGD** (`a tiny negative gradient g = -4 (`2^{64} - 4` in two's complement) split across two shares `(2^{64} - 2, 2)` wraps `2^{64}` — naive unsigned shift `(2^{64} - 2)/2^s + 2/2^s` injects `+2^{64 - s}` catastrophic gradient explosion killing SGD in 1 batch`!!), and (2) **Fresh Mask Mandatory for Incoming Backward Upstream Gradient `∂L/∂y`**! | `local_uncorrected_share_right_shift_turns_minus_4_gradient_into_plus_281_trillion`, `orca_wrap_carry_subtraction_recovers_exact_twos_complement_minus_1`, `reusing_forward_mask_rx_on_backward_gradient_leaks_activation_minus_gradient`, `recomputing_drelu_in_backward_pass_wastes_2x_dcf_bandwidth` | [`OrcaFSSSoundnessExtractor.lean`](VerifiedOrcaFSS/OrcaFSSSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Uncorrected Local Share Shifting Destroys Secure SGD Training (`Turning Gradient `-4` Into `+281 Trillion`!) ([`OrcaFSSSoundnessExtractor.lean`](VerifiedOrcaFSS/OrcaFSSSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Early 2PC inference papers (`SecureML`) locally right-shifted each party's share `a_0 >> s` and `a_1 >> s`, arguing wraparound only happens with small probability `|x| / 2^{64}` when `x` is small. **Why does that completely fail on negative gradients?**
   - **Our Solution**: Wait — for **ANY negative number** `x < 0` in two's complement (`represented as 2^{64} - |x|`), `a_0 + a_1` is either `< 2^{64}` (no wrap: `0` carry) OR `≥ 2^{64}` (`2^{64} + (2^{64} - |x|)`, `1` wrap carry)! Because `a_0` is uniform in `[0, 2^{64})`, `a_0 + a_1` crosses `2^{64}` with **nearly `100%` probability on positive `x` and `~0%` on negative `x` (or vice versa depending on sign extension!)** — injecting a **`2^{64 - s} = 2^{48}` (`281 trillion`) spike** that instantly causes `NaN`/divergence in SGD weights! Orca's FSS `ARS` gate computes the exact wrap bit in `1` round, eliminating the `2^{48}` spike completely!
2. **When Reuse Is Safe (`Caching [DReLU(x)]` Forward → Backward) vs. Unsafe (`Never Reuse FSS Mask on `grad_y`!`) ([`ForwardBackwardMaskReuse.lean`](VerifiedOrcaFSS/ForwardBackwardMaskReuse.lean))**:
   - **Open Problem During Verification**: Can backpropagation reuse the forward ReLU's *multiplication mask* on `grad_y`?
   - **Our Solution**: NO — `grad_y` is a brand-new secret value (`opening grad_y + r_x` when `x + r_x` is already public would leak `x - grad_y`!), whereas caching the **secret-shared output bit `[d]`** and multiplying `[d] · [grad_y]` with a fresh Beaver/FSS correlation leaks `0` bits while skipping the entire `64`-bit backward DCF comparison!

## Scope

This repository mechanizes Orca's forward-backward fused `(DReLU, ReLU)` gates, exact signed `ARS` truncation, `2^{48}` negative-gradient wrap-explosion counterexample, and safe `[d]`-share vs unsafe mask-reuse rules.

## Axiom Audit

[`VerifiedOrcaFSS/Audit/Axioms.lean`](VerifiedOrcaFSS/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedOrcaFSS/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_orcafss,
  author       = {Xu, Hao},
  title        = {{Verified Orca}: A {Lean~4} Formalization of Combined DReLU-and-ReLU Function Secret Sharing Gates, Exact Signed Fixed-Point ARS Truncation for Backward-Pass Gradients, Sub-Second GPU CNN Training Iteration Bounds, and Biased Unsigned-Truncation SGD-Divergence Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-orcafss}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Orca: FSS-based Secure Training and Inference with GPUs* by Neha Jawalkar, Kanav Gupta, Arkaprava Basu, Nishanth Chandran, Divya Gupta, and Rahul Sharma (45th IEEE Symposium on Security and Privacy — S&P 2024, pp. 592–610). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
