# Configurable SH4 clock experiment

## Purpose

Current Flycast exposes an emulated SH4 clock option. A conservative backport
is included in Flycast 2022 Low-End so different values can be tested per game
without changing the accurate default.

This is a timing hack, not a renderer optimization. It may make a game easier
for the host CPU to emulate, but can also change game timing or cause game
logic problems.

## Compatibility properties

- Direct/dArkOS core option: `reicast_sh4clock`
- Current AmberELEC packaged core option: `flycast2022_sh4clock`
- Exposed values: 50, 75, 100-300 MHz in 20 MHz steps, 350 and 400 MHz
- Default: 200 MHz
- At 200 MHz the original Flycast 2021 decoder path is preserved exactly.
- No serialization structures or version numbers are changed.
- Existing save states should therefore remain structurally compatible, but
  loading old and new states still requires an on-device regression test.
- Existing low-end renderer options remain independent and disabled by
  default.
