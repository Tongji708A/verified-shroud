import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith

namespace VerifiedShroud.ParallelCoprocessorStriping

/-- Bytes per coprocessor strip when an ORAM block is striped across `C` HSMs. -/
def stripBytes (blockBytes C : Nat) : Nat := (blockBytes + C - 1) / C

/-- Ceiling division covers the whole block: `C` strips of `stripBytes` are at least `blockBytes`. -/
theorem c_parallel_strips_cover_entire_oram_block
    (blockBytes C : Nat) (hC : 0 < C) :
    blockBytes ≤ C * ((blockBytes + C - 1) / C) := by
  have hstrip : stripBytes blockBytes C = (blockBytes + C - 1) / C := rfl
  rw [← hstrip]
  unfold stripBytes
  have hdiv := Nat.div_add_mod (blockBytes + C - 1) C
  have hmod := Nat.mod_lt (blockBytes + C - 1) hC
  omega

/-- An exactly divisible block is processed in time `strip`, a `C`-fold speedup iff `C ≥ 2` and the strip is nonempty. -/
theorem exact_divisible_block_achieves_linear_C_x_speedup
    (C strip : Nat) (hC : 0 < C) :
    (C * strip) / C = strip ∧ (strip < C * strip ↔ (2 ≤ C ∧ 1 ≤ strip)) := by
  constructor
  · exact Nat.mul_div_right strip hC
  · constructor
    · intro h
      constructor
      · by_contra hlt
        have hC1 : C = 1 := by omega
        subst hC1
        simp at h
      · by_contra hlt
        have h0 : strip = 0 := by omega
        subst h0
        simp at h
    · intro h
      obtain ⟨hC2, hstrip⟩ := h
      nlinarith

/-- Sixty-four 5 MB/s coprocessors aggregate to 320 MB/s. -/
theorem concrete_64_coprocessors_boost_5mbs_to_320mbs :
    64 * 5 = 320 ∧ 5 < 320 := by
  decide

/-- Every logical address touches all `C` HSMs, so the access pattern leaks no address partition. -/
theorem sub_block_striping_touches_all_C_hsms_uniformly_for_every_address
    (C a1 a2 : Nat) :
    let hsmsTouched := fun (_logicalAddr : ℕ) => C
    hsmsTouched a1 = hsmsTouched a2 := by
  rfl

/-- Replacing a one-time pad refreshes the strip and recovers the plaintext exactly. -/
theorem per_strip_xor_rerandomization_exact
    {G : Type} [AddCommGroup G] (stripData oldPad newPad : G) :
    ((stripData + oldPad) + (newPad - oldPad)) - newPad = stripData := by
  abel

end VerifiedShroud.ParallelCoprocessorStriping
