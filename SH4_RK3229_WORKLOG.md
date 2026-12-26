# SH-4 / RK3229 — consolidated work package

## What changed in this package

This is a diagnostic build, not a release-performance optimization.

- Added counters to the SH-4 SSA register allocator for hard/soft flushes, flushed registers, GPR/FPR spills, and SH-4 memory operations.
- Added ARM32-side counters for GPR/FPR preloads and writebacks.
- Added the ARM32 `shop_ifb` fallback opcode histogram hook.
- Kept the existing `SH4Run` timing scope and existing renderer/AICA profiler intact.
- Added a reproducible `classic_armv7_a7` cross-build script with OpenMP disabled and a GitHub Actions workflow.
- All instrumentation is guarded by `LOWEND_PROFILING=1`; it does not alter guest execution semantics. Do not use a profiling build for final FPS claims.

## Static checks performed

- Verified all seven new counter enum entries have matching report names.
- Verified ARM32 fallback, GPR/FPR preload/writeback hooks are present.
- Verified allocator counters are only increments and the memory-op branch preserves the original MMU-only flush condition.
- `SH4Run` scope was already present in this source; it was not duplicated.

## Not yet verified

- No ARM hard-float compiler is installed in the current build container.
- The ARMv7 shared object has not been compiled or executed.
- No FPS, audio, or game-compatibility gain is claimed.

## Build

Run `tools/build-rk3229-sh4-profile.sh` on an Ubuntu machine with the `arm-linux-gnueabihf-` toolchain, or use the workflow at `.github/workflows/build-rk3229-sh4-profile.yml` after placing this source tree in a GitHub repository.

The profiling report is emitted by the core to stderr. Run a fixed scene for several minutes and retain the complete `[LOWEND_PROFILE_CSV]`, `[LOWEND_DYNAREC_CSV]`, and `[LOWEND_DYNAREC]` lines.

## Interpretation

- High `interpreter_fallbacks` plus a concentrated opcode histogram suggests implementing specific SH-4 translations.
- High `gpr_spills` / `fpr_spills` suggests register pressure or poor allocation in generated blocks.
- High hard flushes near fallbacks is expected; optimize only after confirming the helper's register/state dependencies.
- `mmu_memory_ops` counts SHIL memory operations. It is not a count of DRAM bus transactions.
- Existing `sh4_run` timing is inclusive and must not be added to nested timings as if independent.
