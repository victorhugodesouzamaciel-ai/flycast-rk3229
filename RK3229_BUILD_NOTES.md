# Flycast RK3229 build target — first implementation

This source tree adds a dedicated `platform=rk3229` target for the Rockchip
RK3229 (Cortex-A7, ARMv7-A, NEON/VFPv4, hard-float, GLES2) used by the Lakka
Tomate box.

## What changed

- Added a dedicated Makefile target; the existing `classic_armv7_a7` target is
  unchanged.
- Kept ARM SH4 dynarec enabled (`WITH_DYNAREC=arm`, `ARCH=arm`).
- Explicitly compiled the ARM dynarec assembly through the ARM cross-GCC
  driver (the Makefile selects this when `ARCH=arm`).
- Matched the auxiliary ARM dynarec build flags to Cortex-A7 NEON/VFPv4 rather
  than the generic Cortex-A9/VFPv3 fallback.
- Added a manually triggered GitHub Actions workflow that builds both a
  diagnostic core (`LOWEND_PROFILING=1`) and a normal release core
  (`LOWEND_PROFILING=0`), then audits ELF headers, ARM attributes and symbol
  version requirements.

## Deliberately unchanged

- SH4 memory, VMEM, dynarec algorithms, AICA scheduler, TA/render threading,
  GLES renderer and audio mixer behavior.
- `NO_EXCEPTIONS=0` and `NO_NVMEM=0` defaults.
- Texture storage reuse default and audio fidelity settings.

## Build

Run GitHub Actions → **Build Flycast RK3229 (ARMv7 hard-float)** → Run workflow.
The workflow publishes two `.so` files as the `flycast-rk3229-armv7` artifact.

The diagnostic core is for collecting profiler output. The release core is
not instrumented. Neither has been installed on a device or runtime-tested yet.

## Important validation boundary

A Makefile dry-run verified that the RK3229 target emits Cortex-A7 ARMv7-A,
NEON/VFPv4 and hard-float flags, selects the ARM SH4 dynarec, includes the
low-end profiler when requested, and compiles `ngen_arm.S` through the ARM GCC
cross-compiler. A real cross-build and Lakka runtime test are still required.


## Correção do primeiro build (miniupnpc)

O primeiro GitHub Actions build parou porque `make clean` remove `core/deps/miniupnpc/miniupnpcstrings.h`, e o build principal não regenerou esse cabeçalho antes de compilar `miniwget.c`. O workflow agora executa `make -C core/deps/miniupnpc miniupnpcstrings.h` imediatamente após cada limpeza (diagnóstico e release), usando a regra oficial do Makefile da dependência.


## Correção de dependência OpenMP (Lakka RK322X)

A auditoria dos binários produzidos encontrou uma dependência dinâmica de
`libgomp.so.1`, ausente na instalação Lakka RK322X testada. O alvo dedicado
`rk3229` agora desativa OpenMP (`HAVE_OPENMP=0`), e os dois comandos do
workflow também passam explicitamente `HAVE_OPENMP=0` para evitar que uma
configuração de linha de comando ou padrão global reative `-fopenmp`. Com a
opção desativada, o Makefile define `TARGET_NO_OPENMP` e não adiciona
`-fopenmp` às etapas de compilação/link.

Esta alteração remove a causa esperada da dependência de `libgomp.so.1`; isso
só será confirmado após o novo GitHub Actions build e a inspeção de
`DT_NEEDED` dos dois `.so`. O desempenho do caminho sem OpenMP ainda precisa
ser medido no hardware.
