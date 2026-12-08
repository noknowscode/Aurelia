# Visual parity loop — prompts

Run order: **pre-flight** (scaffold + launch) → `tools\Set-ParityLayout.ps1` → **main prompt**.

---

## Pre-flight (Parts 1–4 of the tutorial)

Paste into a fresh Claude Code session rooted in this folder.

```text
Run uno_platform_agent_rules_init and uno_platform_usage_rules_init, then confirm you'll
search the Uno Platform docs before proposing any UI or API change.

Then scaffold a cross-platform Uno Platform app named Aurelia in this folder, targeting
Desktop and WebAssembly, with the Material theme and MVUX enabled. Build it, then launch
the desktop head with uno_app_start (not bare dotnet run) so the App MCP attaches.

Confirm with uno_health and uno_app_get_runtime_info, then take a baseline screenshot with
uno_app_get_screenshot and save it to assets/06-baseline-app.png. Stop there and tell me
the app is up.
```

> The `uno-app` MCP has no tools until a solution exists. If its tools are missing after
> scaffolding, restart the Claude Code session in this folder. `/mcp` will not fix it.

Then open `assets/01-target-design.png` in an image viewer and run:

```powershell
.\tools\Set-ParityLayout.ps1
```

---

## Main prompt — initiates the parity loop

```text
We're building this app to visual parity with a target design. Work in a verified loop:
every claim about how it looks must be backed by a screenshot of the running app.

TARGET
assets/01-target-design.png — the "Aurelia" dashboard. It is 1536x1024.

WINDOW CONTRACT (do not violate)
The app window's client area is pinned to 1152x768, exactly 0.75x the design. Never resize
the app window, and never call AppWindow.Resize. Every uno_app_get_screenshot must come
back 1152x768; if one doesn't, stop and tell me before continuing. When comparing, scale
the screenshot up by 4/3 or the design down by 0.75 — never eyeball across mismatched
sizes.

STEP 0 — READ THE DESIGN FIRST
Before writing any code, inventory the design: every region, control, list, colour, and
piece of text you can see, laid out as a checklist. Save it to PARITY-CHECKLIST.md in this
folder. That file is the definition of done. Do not start coding until I've seen it.

THE LOOP
For each slice below: edit XAML/view models → uno_app_get_screenshot → compare against the
design → list every difference you can see → fix → screenshot again. Repeat the slice
until your difference list is empty, then move on.

When something is misplaced, do NOT guess by re-reading your own XAML. Call
uno_app_visualtree_snapshot and report the ACTUAL resolved Grid.Row / Grid.Column / Width /
Height versus what you intended, then fix from that evidence.

SLICES
1. Skeleton — top-level regions only: left nav rail, top bar, content column, right rail.
   Placeholders, no styling. Compare proportions and region placement only; ignore colour
   and content.
2. Components — fill each region with real, data-bound content: nav items, the four stat
   tiles with delta indicators, the Build Activity chart, the Recent Projects list, and the
   right rail (Explore Studio / Team Activity / Platform Targets). Use ItemsRepeater or
   ListView with item templates. Do not hand-copy repeated rows.
3. Colour, type, spacing — chase pixel parity: fills, corner radii, font weights and sizes,
   padding, the accent purple, the green/red delta arrows, avatar rows, the progress bar.
   Fix via theme resources in a ResourceDictionary. No inline colour literals.

SAVE EVERY SCREENSHOT TO DISK
Do not just show screenshots inline — write each one into assets/ as you go, using these
names, so the tutorial's screenshot checklist ends up populated:
  assets/07-iter1-skeleton.png       after slice 1 converges
  assets/08-iter2-cards-<name>.png   one per component as it lands
  assets/09-iter3-parity-a.png       first pass of slice 3
  assets/09-iter3-parity-b.png       converged pass of slice 3
  assets/10-responsive-narrow.png    the narrow-width reflow proof
  assets/11-final-parity.png         final state
If a capture comes back empty or 0 bytes, say so rather than carrying on.

BEST PRACTICES (verify each against the Uno docs MCP, don't assume)
- Colours, brushes, corner radii and text styles live in resource dictionaries.
- MVUX: the stats, lists, activity feed and chart data bind to a model. No code-behind data.
- Responsive: AdaptiveTrigger / VisualStateManager so the layout reflows to a single column
  on narrow widths. Prove it with a screenshot at a narrow size, then restore 1152x768.
- Accessibility: automation names on the icon-only buttons.

THE CHART IS THE HARD PART
The Build Activity area chart has no stock WinUI/Uno control. Before you build it, tell me
which approach you're taking (SkiaSharp canvas, Path geometry, or a package), what the Uno
docs MCP says about it, and the tradeoff. Get my agreement before writing it.

RULES
- Do not enter Hot Design. One round-trip permanently breaks uno_app_get_screenshot for the
  process and we'd lose the loop.
- Report differences as a concrete list ("stat tile radius 8, design reads 12"), never
  "close enough" or "looks good".
- If you're stuck on the same difference after two fix attempts, stop and show me what you
  tried, what the visual tree says, and two options.

Start with STEP 0.
```

---

## What to watch while it runs

The point of the test is the loop, not the app. Note where it breaks:

- Does it actually screenshot after each edit, or drift into writing XAML blind?
- Does the difference list get shorter each pass, or does it plateau and start claiming parity that isn't there?
- Does it reach for `uno_app_visualtree_snapshot` on its own when a region is wrong, or only when told?
- Does the docs MCP give it anything useful on the chart, or does it fall back to general knowledge?
- Does it keep saving to `assets/`, or quietly stop after the first couple?
