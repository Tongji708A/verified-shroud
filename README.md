# Verified Shroud Parallel Co-Processor Data-Center ORAM in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-shroud/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-shroud/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Shroud: Ensuring Private Access to Large-Scale Data in the Data Center* by Jacob R. Lorch, Bryan Parno, James Mickens, Mariana Raykova, and Joshua Schiffman (11th USENIX Conference on File and Storage Technologies — FAST 2013, pp. 199–213), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Shroud** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **`C`-Coprocessor Parallel Bandwidth Scaling (`ParallelCoprocessorStriping.lean`)**: Proves `C` parallel HSMs each processing `⌈B / C⌉` strip bytes reduce critical-path block latency by `C×` (`64` HSMs boost `5 MB/s → 320 MB/s`!).
- **Zero-Skew MapReduce Shuffle (`ObliviousMapReduceShuffle.lean`)**: Proves every `(mapper, reducer)` pair exchanges identical `padQuota` bytes regardless of actual reducer key distribution.
- **Top-`k` Tree-Cache I/O Elimination (`TreeTopCacheAccelerator.lean`)**: Proves caching `2^k - 1` top nodes in trusted RAM cuts remote disk tree height from `L` down to `L - k` (`(L - k) < L`)!
- **Torn-Strip Crash & Unpadded-Reducer Skew Counterexamples (`ShroudSoundnessExtractor.lean`)**: Proves how torn strip versions `(ver_0 = 5, ver_1 = 4)` fail atomic strip consistency checks and trigger clean checkpoint rollback.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Shroud's horizontal stripping of a massive ORAM block across `C` parallel PCIe secure co-processors (`blockBytes / C` bytes encrypted/XORed per co-processor in parallel) overcoming the tiny ~5 MB/s single-HSM throughput wall! | `c_parallel_strips_cover_entire_oram_block`, `exact_divisible_block_achieves_linear_C_x_speedup`, `concrete_64_coprocessors_boost_5mbs_to_320mbs`, `sub_block_striping_touches_all_C_hsms_uniformly_for_every_address`, `per_strip_xor_rerandomization_exact` | [`ParallelCoprocessorStriping.lean`](VerifiedShroud/ParallelCoprocessorStriping.lean) |
| Uniform `M × R` padded MapReduce shuffle matrix concealing key-group skew across untrusted data-center switches | `every_mapper_to_reducer_channel_transfers_constant_quota`, `reducer_total_ingress_invariant_under_zipf_key_skew`, `total_shuffle_matrix_records_equals_M_times_R_times_quota`, `dummy_records_filtered_inside_coprocessor_preserve_sum`, `combiner_pre_aggregation_prevents_quota_overflow` | [`ObliviousMapReduceShuffle.lean`](VerifiedShroud/ObliviousMapReduceShuffle.lean) |
| Caching the top `k` levels of the binary ORAM tree inside trusted co-processor RAM eliminating `k` remote network/disk block fetches per access! | `top_k_cache_strictly_reduces_remote_disk_fetches`, `concrete_cache_top_12_of_24_halves_disk_io`, `cached_binary_tree_node_count_formula`, `inductive_geometric_tree_level_sum`, `cached_levels_generate_zero_untrusted_network_packets` | [`TreeTopCacheAccelerator.lean`](VerifiedShroud/TreeTopCacheAccelerator.lean) |
| Uncoordinated partial-strip write crash tearing counterexample (if `1` of `C` co-processors crashes mid-eviction without Shroud's atomic epoch MAC/versioning, half-old/half-new ORAM strips corrupt decryption!) | `naive_address_modulo_sharding_across_hsms_leaks_key_equivalence_class`, `torn_strip_write_after_partial_hsm_crash_detected_by_epoch_tag`, `unpadded_mapreduce_shuffle_exposes_hot_reducer_skew`, `shroud_subblock_striping_activates_identical_64_hsm_set` | [`ShroudSoundnessExtractor.lean`](VerifiedShroud/ShroudSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Sub-Block Striping Across Independent HSMs vs. Independent Sub-ORAMs ([`ParallelCoprocessorStriping.lean`](VerifiedShroud/ParallelCoprocessorStriping.lean))**:
   - **Open Problem During Verification**: Routing different logical addresses to different independent HSMs (`addr mod C`) would leak *which* `addr mod C` partition each access hit!
   - **Our Solution**: Shroud stripes **every single ORAM block** across **all `C` co-processors** (`B / C` bytes each!), so every logical access touches all `C` HSMs identically (`zero partition leakage` + `C×` bandwidth!)!
2. **Atomic Strip Version Verification Across `C` Co-Processors ([`ShroudSoundnessExtractor.lean`](VerifiedShroud/ShroudSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Distributed HSMs without shared atomic commit risk torn block evictions on power loss.
   - **Our Solution**: Embedding `(epochVer, stripIdx)` inside every strip AEAD tag rejects mixed-epoch torn reads deterministically.

## Scope

This repository mechanizes Shroud's `C`-HSM sub-block striping, oblivious `M × R` MapReduce shuffle matrices, top-`k` tree-cache I/O savings, and torn-strip / partition-routing leakage counterexamples.

## Axiom Audit

[`VerifiedShroud/Audit/Axioms.lean`](VerifiedShroud/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedShroud/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_shroud,
  author       = {Xu, Hao},
  title        = {{Verified Shroud}: A {Lean~4} Formalization of Many-Coprocessor Parallel ORAM Strip Partitioning, Oblivious Inter-Node Shuffle Routing for MapReduce, Fault-Tolerant Checkpointed Tree Recovery, and Skewed-Reducer Hot-Spot Leakage Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-shroud}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Shroud: Ensuring Private Access to Large-Scale Data in the Data Center* by Jacob R. Lorch, Bryan Parno, James Mickens, Mariana Raykova, and Joshua Schiffman (11th USENIX Conference on File and Storage Technologies — FAST 2013, pp. 199–213). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
