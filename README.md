# Aurelia — visual-parity-loop tutorial test run

Test bed for the tutorial at
`UnoVault/04-Content/Deep-Guides/Visual parity loop/tutorial.md` (copied here as
`tutorial.md`). Goal: run the tutorial step by step as written and record where the flow
breaks or the result falls short.

## What is already set up

| Item | State |
|------|-------|
| `assets/01-target-design.png` | The target design, copied from the tutorial's `assets/Desktop-build-VPL.png` and renamed to the filename the tutorial references. |
| `tutorial.md` | Copy of the tutorial under test. |
| `.mcp.json` | `uno` (docs MCP) + `uno-app` (App MCP) registered. Trimmed from the canonical template — the `unoannotation` entry was dropped because `D:\` is not mounted and it would fail on start. |
| `PARITY-PROMPT.md` | The pre-flight prompt and the main loop-initiating prompt, ready to paste. |
| `tools/Set-ParityLayout.ps1` | Arranges terminal + design (left, stacked) and the app (right), pinning the app's client area to 1152x768. |

Nothing is scaffolded. Part 3 of the tutorial creates the app; that is a step under test.

## Environment verified (2026-08-10)

- .NET SDK `10.0.302` (also 10.0.301, 10.0.103, 9.x present)
- `Uno.Templates 6.6.42` installed; `dotnet new unoapp` resolves
- `uno.check 1.34.1` and `uno.devserver 6.5.64` on PATH

## Known deviations from the tutorial text

1. **The target design does not match the tutorial prose.** `tutorial.md` describes
   *JurSpace*, a Russian legal case-management dashboard (Юридическое пространство, status
   pills `срочное`/`в работе`/`ожидание`, a "Май 2026" calendar). The only asset that
   exists is a different design: **Aurelia**, an English dev-tooling dashboard — left nav
   rail, four stat tiles (Projects / Builds / Issues / Team Activity), a Build Activity
   area chart, a Recent Projects list, and a right rail (Explore Studio / Team Activity /
   Platform Targets). This run builds Aurelia. The prose in Part 2 (design readout) and
   Appendix B (JurSpace palette, Russian labels) will need rewriting either way.

2. **Part 1 is pre-done.** `.mcp.json` is already here, so `uno-devserver mcp install
   claude-code` is skipped. Delete `.mcp.json` first if you want to test that command.
   Note the global `uno-devserver` is `6.5.64` while projects here run Uno.Sdk 6.6.x; the
   `dotnet dnx -y uno.devserver` form in `.mcp.json` pulls current instead.

3. **The App MCP will not be live until the app exists.** `.mcp.json` is read from the
   Claude Code session root, and `uno-app` only surfaces its tools once a solution is
   present and an app is attached. Expect to restart the session in this folder after the
   Part 3 scaffold — that restart is itself worth noting as a tutorial gap.

## Start here

Open a fresh Claude Code session rooted in this folder, then begin at Part 1 (or Part 2 if
you accept the pre-done MCP config).
