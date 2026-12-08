# Aurelia — Parity Checklist

Definition of done for the visual-parity loop. Every value below was **measured from
`assets/01-target-design.png` by pixel scan**, not estimated by eye. Nothing here is
implemented yet.

- Design space: **1536 x 1024** (mockup, includes backdrop)
- Design **card** (the actual app): **1492 x 978**, at design offset (22, 23)
- App client: **1492 x 978** — pinned to match the card exactly
- **Scale policy: 1:1. No scaling anywhere.** Target parity: **95%**.

**Window contract (revised, supersedes the 1152x768 original):**
every `uno_app_get_screenshot` must come back **1492 x 978**. Re-pin with
`.\tools\Set-ParityLayout.ps1 -ClientWidth 1492 -ClientHeight 978`.
Never call `AppWindow.Resize` (documented silent no-op on `net10.0-desktop`).

**1:1 reference:** `logs/design-card-1to1.png` is the design card with the mockup backdrop
cropped away. It is exactly 1492x978, so it overlays our screenshots pixel-for-pixel with no
resampling. Compare against that file, not the raw 1536x1024 mockup.

---

## 0. Scale policy and what the design frame actually is

### 0.1 We build at the design's native scale, in a window sized to the design (decided)

The app renders at **1:1 with the design**, and the window was enlarged to the design card's
own size so nothing has to be squeezed. A 28px heading is 28px; a 12px radius is 12px; a 59px
row is 59px; the content column is **827** wide, exactly as designed.

| Aspect | Resolution |
|---|---|
| Scale | 1:1. Nothing multiplied by 0.75. |
| Width | Full design widths fit — no squeeze, no compromise on the content column. |
| Height | Full design height fits — content should **not** need to scroll at 1492x978. |
| Comparison | Element crops at 1:1 against `logs/design-card-1to1.png`. No resampling. The prompt's "scale by 4/3" rule is void. |

Everything in this file — type, radii, widths, heights, gaps — is now used **literally**.
A pixel diff against the reference crop is the parity measure.

### 0.2 The design frame is a mockup; we do not build it (decided)

Pixel scan of the frame:

| Thing | Measured | Build it? |
|---|---|---|
| Lavender backdrop | Full 1536x1024, gradient `#D7D9E3` (TL) → `#E2E3F3` (BR) | **No** — mockup presentation |
| App card (rounded, white) | x **22 → 1513**, y **23 → 1000** = **1492 x 978** | **Yes — this is the app**, filling the client edge to edge |
| OS window glyphs (min/max/close) | ~y 12, x ~1430–1516, drawn on the backdrop | **No** — our window has a real title bar |

A normal desktop app does not paint its own desktop or draw counterfeit window buttons.

---

## 1. Global tokens

### 1.1 Colour — all values sampled, none guessed

| Token | Hex | Where measured |
|---|---|---|
| `BackdropStart` | `#D7D9E3` | (4,4) |
| `BackdropEnd` | `#E2E3F3` | (1530,1018) |
| `CardBackground` | `#FDFDFE` | stat tile interior |
| `PageBackground` | `#FDFDFE` | gap between cards — **identical to card fill** |
| `NavRailBackground` | `#FAFAFC` | (120,590) |
| `NavActivePill` | `#F2F0FB` | (130,130) |
| `SearchPillFill` | `#F3F3F7` | (1100,50) |
| `ExploreCardFill` | `#F2F1FB` | (1180,195) |
| `AccentPurple` (solid) | `#7551F0` | progress bar left |
| `AccentGradientStart` | `#764DEE` | New Project btn left |
| `AccentGradientEnd` | `#894AEE` | New Project btn right |
| `TextPrimary` | `#000000`–`#06070E` | headings, stat numbers |
| `TextSecondary` | `#3F435B` | subtitle, stat labels |
| `TextTertiary` | `#606476` | "Updated 2h ago" |
| `LinkPurple` | `#4D2EDE` | "View all projects" |
| `PositiveGreen` | `#07A55D` | delta text + arrows |
| `SparkleOrange` | `#F57636` | Unlock Pro icon |

Stat-tile icon chip fills (each a different tint):

| Chip | Hex |
|---|---|
| Projects | `#F4F4FE` |
| Builds | `#F3F1FE` |
| Issues | `#FDF4F8` (pink) |
| Team Activity | `#F3F0FD` |

- [ ] **Cards are NOT distinguished by fill.** Page bg and card fill both measure `#FDFDFE`.
      Cards read as cards only via a ~1px border + soft shadow. Do not fake separation with a
      grey page background.
- [ ] All of the above live in a `ResourceDictionary`. No inline colour literals anywhere.

### 1.2 Corner radius

| Element | Measured (used as-is) |
|---|---|
| Content cards (Recent Projects arc profile, cleanest read) | **12** |
| Stat tiles | **~7** (needs confirm in slice 3) |
| Nav active pill | **12** (h=45, so not a stadium) |

- [ ] Confirm stat-tile vs content-card radius against a real screenshot in slice 3 — the two
      scans disagree and I will not guess which is right.

### 1.3 Type — cap-height measured, font size derived at cap/0.72

| Role | Cap height | Font size (used as-is) |
|---|---|---|
| Greeting "Good morning, Developer" | 20 | **28** |
| Stat number "24" | 22 | **31** |
| Wordmark "Aurelia" | 13 | **18** |
| Card title "Build Activity" | 12 | **17** |
| Nav label "Home" | 11 | **15** |
| Stat label "Projects" | 9 | **12** |
| Body / subtitle | — | **14** |

- [ ] Type styles live in a `ResourceDictionary`, not inline `FontSize`.
- [ ] Sizes are used **literally** — no 0.75 scaling. Text stays at normal desktop reading size.

---

## 2. Layout skeleton (slice 1 target)

All coordinates design-space.

```
app card  x 22..1513   y 23..1000
├── nav rail        x 22..270    (250 wide)   divider 1px at x=270..271
├── top bar         y 23..92     (69 tall)    bottom divider at y=92
├── content column  x 301..1128  (827 wide)
└── right rail      x 1155..1488 (333 wide)
```

Client is 1492x978, so design coordinates map by simply subtracting the card origin (22, 23).

| Region | Design x-range | Width | Client x-range |
|---|---|---|---|
| Nav rail | 22..270 | **250** | 0..248 |
| Content column | 301..1128 | **827** | 279..1106 |
| Right rail | 1155..1488 | **333** | 1133..1466 |
| Gap: content → right rail | — | 27 | — |
| Padding: nav divider → content | — | 29 | — |
| Padding: right rail → card edge | — | 25 | — |
| Top bar height | 23..92 | **69** | 0..69 |

Width check: 250 + 29 + 827 + 27 + 333 + 25 = **1491** ≈ 1492. Budget closes.

Vertical stack, content column (all heights literal; total fits in 978, no scroll expected):

| Block | y range | Height |
|---|---|---|
| Greeting | 110..185 | 75 |
| Stat tiles row | 202..351 | 149 |
| Build Activity card | 372..660 | 288 |
| Recent Projects card | 677..975 | 298 |
| Gaps between blocks | 17–21 | ~19 |

Vertical stack, right rail:

| Block | y range | Height |
|---|---|---|
| Explore Studio | 146..371 | 225 |
| Team Activity | 390..710 | 320 |
| Platform Targets | 729..974 | 245 |
| Gaps | 18–19 | ~18 |

- [ ] Four top-level regions present at the exact widths above
- [ ] Nav rail divider is a hairline, not a gap
- [ ] No scrollbars at 1492x978 — everything fits
- [ ] Right rail bottom (974) and content column bottom (975) align

---

## 3. Left nav rail

- [ ] Logo mark (rounded-square, purple/blue gradient glyph) + wordmark **"Aurelia"** (~18px)
- [ ] Nav group 1: **Home** (active), **Projects**, **Design System**, **Components**, **Templates**
- [ ] Visual gap, then group 2: **Team**, **Analytics**, **Settings**
- [ ] Active item = filled pill, `#F2F0FB`, **x 42..252 (211 wide) x 45 tall, r12**, purple icon,
      near-black label; inactive = no fill, grey icon `#69707E`-ish, label `#414557`
- [ ] Item pitch measured at **~51px** (Home 142 → Projects 193 → Design System 244 …)
- [ ] Each item has a 20x20-ish outline icon left of the label
- [ ] **Unlock Pro card**, y 698..903 (205 tall): orange sparkle icon, title "Unlock Pro",
      body "Get advanced features, AI assistance and priority support.", purple gradient
      **"Upgrade Now"** button (`#8449ED` → `#9048EF`)
- [ ] Bottom row: collapse icon + **"Collapse"** label, y ≈ 960
- [ ] Rail background `#FAFAFC`, slightly greyer than the content area

---

## 4. Top bar

- [ ] Search pill: **x 1009..1323 (314 wide) x 54 tall**, fill `#F3F3F7`, magnifier icon,
      placeholder **"Search anything…"**, right-aligned **`Ctrl` `K`** key hints
- [ ] Notification bell icon button
- [ ] Settings gear icon button
- [ ] Avatar (circular photo) with **green online dot** bottom-right
- [ ] 1px bottom divider at y=92 spanning the content area
- [ ] **Accessibility:** `AutomationProperties.Name` on bell, gear, avatar, and search

---

## 5. Greeting block

- [ ] **"Good morning, Developer 👋"** — ~28px, near-black, waving-hand emoji inline
- [ ] **"Here's what's happening with your projects today."** — ~14px, `#3F435B`

---

## 6. Stat tiles (4 across)

Measured: tile 1 x301..497, tile 2 x512..707, tile 3 x721..916, tile 4 x932..1128.
**Each ~196 wide x 149 tall, gap ~15** — all literal, since the content column is full width.

Per tile, top to bottom: icon chip (rounded square, ~28px) + label on one row; big number;
delta row.

| # | Icon chip | Label | Value | Delta |
|---|---|---|---|---|
| 1 | folder, `#F4F4FE` | Projects | **24** | ↑ 12% from last week |
| 2 | chart-square, `#F3F1FE` | Builds | **58** | ↑ 18% from last week |
| 3 | warning triangle, `#FDF4F8` | Issues | **3** | ↓ 25% from last week |
| 4 | people, `#F3F0FD` | Team Activity | **87%** | ↑ 8% from last week |

- [ ] Number ~31px, near-black
- [ ] Delta arrow + percentage in `#07A55D`, then "from last week" in `#414658`
- [ ] **All four deltas are GREEN, including Issues ↓25%** (down is good for issues).
      Sampled: `#07A55D`, `#018C51`, `#079A51`, `#067C49`. **There is no red delta in this
      design** — see Open Question 2.
- [ ] Bound via MVUX to a model collection, rendered with `ItemsRepeater`. Not four hand-copied blocks.

---

## 7. Build Activity chart card

- [ ] Card x301..1128, y372..660
- [ ] Title **"Build Activity"** (~17px) top-left
- [ ] **"This Week"** dropdown top-right (bordered, chevron)
- [ ] Y axis labels **0, 20, 40, 60, 80, 100**; horizontal gridlines measured at
      y = **610, 578, 544, 512, 479, 446** (pitch ≈ 33)
- [ ] X axis labels **Mon Tue Wed Thu Fri Sat Sun**, baseline y ≈ 630
- [ ] Plot area approx x 350..1107
- [ ] Smooth (spline) area curve, stroke purple `#6345E8`-family, ~2px
- [ ] Area fill = vertical gradient from `#E7E2FC` at the curve fading to transparent/white
      at the axis (sampled ramp `#F3F0FD` → `#FEFEFE`)
- [ ] Highlight dot on **Fri** at y≈472, with a rounded tooltip chip above reading **"78"**
      in purple
- [ ] Data bound from the model, not hardcoded in the view
- [ ] **Approach must be agreed before building — see Open Question 5**

---

## 8. Recent Projects card

- [ ] Card x301..1128, y677..975
- [ ] Header: **"Recent Projects"** (~15px cap) left, **"View all projects"** link `#4D2EDE` right
- [ ] 4 rows, **pitch 59px**, hairline dividers at y = **785, 844, 903**
- [ ] Each row: rounded-square tinted icon | name + subtitle | "Updated …" | avatar stack | "⋯"

| Project | Subtitle | Updated | Avatars |
|---|---|---|---|
| Uno Chefs | C# • Uno Platform | Updated 2h ago | 4 |
| Finance Dashboard | C# • Uno Platform | Updated 5h ago | 3 |
| Inventory Mobile | C# • Uno Platform | Updated 1d ago | 3 |
| Design System | C# • Uno Platform | Updated 2d ago | 3 |

- [ ] Row icons are distinct tints: chef hat (orange/cream), bar chart (green), cube (blue),
      diamond (purple)
- [ ] Name ~11px cap `#000`; subtitle ~9px cap grey; "Updated" `#606476`
- [ ] Avatars overlap left-to-right, circular, white ring
- [ ] `ItemsRepeater` / `ListView` with an item template. **No hand-copied rows.**
- [ ] `AutomationProperties.Name` on each "⋯" overflow button

---

## 9. Right rail — Explore Studio

- [ ] Card x1155..1488, y146..371, fill `#F2F1FB` (tinted, unlike the white cards)
- [ ] Title **"Explore Studio"** + sparkle icon top-right
- [ ] Body **"Start from a prompt, choose a template or import your designs."**
- [ ] Primary button **"+ New Project"** — measured **x1174..1468 (295 wide) x 41 tall**,
      purple gradient `#764DEE` → `#894AEE`, white label
- [ ] Secondary button **"Import Figma File"** — white fill, border, Figma logo glyph

---

## 10. Right rail — Team Activity

- [ ] Card x1155..1488, y390..710
- [ ] Header **"Team Activity"** + **"View all"** link right
- [ ] 5 rows, each: circular avatar | bold name + regular action text | trailing status icon

| Name | Action | Trailing icon |
|---|---|---|
| Sarah | committed changes | git-branch, purple |
| Mike | opened an issue | warning triangle, red |
| Jenny | updated a component | cube, blue |
| Alex | merged a pull request | git-merge, green |
| You | deployed to staging | cloud, blue |

- [ ] Name is weight-differentiated from the action text within one line
- [ ] Bound to a model feed, `ItemsRepeater` with template

---

## 11. Right rail — Platform Targets

- [ ] Card x1155..1488, y729..974
- [ ] Header **"Platform Targets"** + **"Manage"** link right
- [ ] 5 tiles in a row, each = rounded square logo tile + caption:
      **WebAssembly, Windows, Android, iOS, macOS**
- [ ] Caption **"5 / 5 Targets Active"**
- [ ] Progress bar, **100% filled**, purple `#7551F0`, fully rounded, spanning the card width
- [ ] Track colour is not observable (bar is full) — pick a token and note it

---

## 12. Cross-cutting requirements

- [ ] Every colour, brush, radius and text style in a `ResourceDictionary` merged from `App.xaml`
- [ ] MVUX: stats, projects list, activity feed, platform targets and chart series all bind to
      a model. **No data in code-behind.**
- [ ] Responsive: `AdaptiveTrigger` / `VisualStateManager` reflow to a single column at narrow
      width; proven by `assets/10-responsive-narrow.png`, then restored to 1152x768
- [ ] `AutomationProperties.Name` on every icon-only button (bell, gear, avatar, ⋯ overflow,
      collapse, sparkle)
- [ ] No `AppWindow.Resize` anywhere in the codebase
- [ ] Every screenshot 1152x768, written to `assets/` under the agreed names

---

## Decided

**Scale — 1:1, design-native, window sized to the design.** Not 0.75, and not squeezed into a
small viewport. The client is pinned to the design card's own 1492x978, so every value in this
file is used literally and a pixel diff against `logs/design-card-1to1.png` is the parity
measure. Target: **95%**. See §0.1.

**Frame — card only.** No lavender backdrop, no counterfeit min/max/close glyphs. See §0.2.

**Deltas — all green.** All four measure green (`#07A55D`, `#018C51`, `#079A51`, `#067C49`),
including Issues ↓25%, because fewer issues is good. No red state is invented. Overriding this
would mean deviating from the design, so it stays unless told otherwise.

## Open Questions

**1. Missing assets.** The design uses photographic avatars (5 distinct people in Team
Activity, plus overlapping stacks of 3–4 in Recent Projects), the Figma logo, five platform
logos (WebAssembly, Windows, Android, iOS, macOS) and four project glyphs. **None exist in this
repo.** Do I generate stand-ins (initial-based avatar circles, vector platform glyphs), or will
you supply assets? Parity in §8, §10 and §11 is capped until this is decided. Does not block
slice 1.

**2. The chart approach — I owe you a proposal before writing it.** Not yet researched. I'll
query the Uno docs MCP and come back with SkiaSharp canvas vs `Path` geometry vs a package,
with the tradeoff, and get agreement first. Does not block slice 1.

Noted for slice 3: a **Viewbox-scaled layout is off the table**. It would hand us exact
geometry for free but scales instead of reflowing, so it cannot satisfy the responsive
single-column requirement.

---

*Nothing implemented yet. Slice 1 (skeleton) is unblocked by both open questions.*
