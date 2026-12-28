---
name: quickshell-design
description: Review, refine or redesign the native Quickshell UI in this repository. Use for art direction, screenshot critique, alternative layouts and interactions, or QML work on the bar, menus, dialogs and shared controls. Cover visual hierarchy, desktop density, focus, accessibility and motion. Skip packaging, IPC and service work without visible effects.
---

# Quickshell desktop design

Use `modules/home/desktop/quickshell/AGENTS.md` for component ownership, code conventions and runtime checks. This skill covers visual and interaction decisions. Prioritize legibility, safe actions and reliable input.

## Choose the mode

Infer the mode from the requested outcome. A screenshot can support any mode. Keep critique and concept requests read-only. Implement only when the user asks for changes.

| Mode | When to use it | What to deliver |
| --- | --- | --- |
| **Review** | The user asks what feels wrong, whether a pattern works or how two versions compare. | Rank findings by impact. Identify what already works, the visible symptom, likely cause, design opportunity and a test for each important finding. Distinguish defects from aesthetic preferences. |
| **Refine** | The user wants polish, better balance, tighter density or clearer interaction within a familiar task flow. | Choose a visual goal and adjust the elements that contribute to it together. Preserve familiar actions and spatial anchors. Compare the result with the original and point out the perceptible improvement. |
| **Redesign** | The user wants a new direction, a new surface or a different way to accomplish a task. | Reconsider grouping, hierarchy, geometry and interaction. Explore distinct approaches, recommend one and explain what it improves, what it costs and which traits still connect it to the shell. |

A narrow fix rarely needs competing concepts. For an open redesign, explore before settling on the simplest adequate implementation. If the user already chose a direction, develop it. Keep any wider proposal separate from the requested change.

## Set the art direction

Start with the user's task and the desired first impression. Describe the direction in one concrete sentence, then translate it into visible choices. For example, “Make the device list easy to scan at a glance, with a quiet resting state and unmistakable keyboard focus.” Align names in one column, reduce repeated metadata, give the current device a persistent mark and reserve the strongest local contrast for focus.

The shell's recognizable qualities are compact proportions, a measured monospace rhythm, clear silhouettes and restrained use of color. Flat surfaces, square corners and fine separators are current expressions of those qualities. A different edge treatment, type scale, grouping or density can work if it strengthens the intended effect across states. Name what the new treatment achieves and compare it with a sibling surface. Aesthetic improvement can justify a change even when the original is functional.

Inspect the active theme, icon helpers and the closest existing surface. Trace service state through the UI to the control. Separate explicit requirements from current styling choices. Read dimensions and timing from the implementation. Compare geometry in logical pixels.

Do not equate visual refinement with adding rounded corners, shadows, gradients, transparency or animation. Introduce visual treatments only when they strengthen the intended direction. Prefer deliberate composition over decorative complexity.

## Compose for the surface

| Surface | What to check |
| --- | --- |
| Bar | Keep the clock centered as workspaces grow and devices appear. Use compact status glyphs and reserve detailed labels for menus. |
| Menu | Test the hierarchy at the shared content width. Count popup padding once. Compare all menus before changing the width. |
| Header | Align icon slots, text baselines and trailing toggles across menus. Let the text column flex. Transient status changes should keep the list steady. |
| Pairing and authorization | Separate device identity, requested permission and decision. Keep the full code, address and service identifier readable when shown. Allow long prompts to wrap. |

### Balance, rhythm and negative space

- **Reading order.** Decide what should register first, what explains it and what the user can do next. Look at the whole surface at reduced size. If repeated buttons dominate the device names, reduce their resting contrast or regroup secondary actions before making every name bolder.
- **Balance.** Compare the visual weight of filled areas, bright glyphs, dense text and empty regions. A small saturated mark can outweigh a long muted label. Keep the bar clock on its independent center anchor and balance crowded sides through spacing, grouping or emphasis.
- **Rhythm.** Follow the text origins, baselines and trailing edges down several rows. Repeat intervals within a group and use a larger pause at a task boundary. Break the rhythm deliberately for a pairing code, an expanded editor or an urgent recovery action.
- **Negative space.** Give empty space a job. Separate unrelated controls, isolate a decision or leave room for changing status. Try removing a divider and adjusting the gap. Keep the version that makes grouping clearer. Check both a single device and a full list before deciding an inset is wasteful.
- **Optical alignment.** Compare visible ink, baseline and perceived center at normal size. A thin outline and a filled icon can need different visual sizes inside equal targets. Compare glyph advance width with `tightBoundingRect`. Test representative icons at different scales before adding a glyph-specific offset.

### Explore alternatives

For a consequential choice, sketch different arrangements with the same real labels, width and states. Vary a meaningful decision such as what stays visible, where the primary action sits or how detail opens. A compact text sketch is enough to compare structure. Use rendered examples when judging type, color or optical balance.

For example, a Bluetooth redesign could keep Connect and trust controls visible on every row, or keep Connect visible and reveal trust and removal in an expanded detail area. Compare how many devices remain visible, how easily users discover trust, the number of keyboard stops and the risk of activating Forget. Check what happens when a connection changes and the list reorders mid-action. Favor the arrangement that best serves the stated goal. Preserve a direct keyboard path in either case.

When useful, study relevant desktop interfaces and visual references for composition, density, hierarchy and interaction patterns. Extract the underlying design principles rather than copying their appearance. Adapt them to the shell's identity, native Qt Quick behavior and constraints.

### Read screenshots as evidence

1. Inspect the full frame first. Locate the first point of attention, follow the likely scan path and compare the surface with the surrounding desktop. Note when a crop hides the popup anchor or screen edges.
2. At native image size, compare repeated gaps, text baselines, icon ink, target bounds and the outer frame. Use magnification to diagnose an edge or offset, then judge its importance at viewing size. Distinguish image pixels from QML logical units until output scale and resizing are known.
3. Connect each observation to a testable explanation. If a name seems indented, compare the icon slot, row padding and parent margins before changing any of them. Check the actual font, theme and bindings. A still image alone cannot establish focus order, hit areas, timing or failure recovery.
4. Compare like-for-like captures with the same content, state, scale and backdrop. Then vary one stress case. If captures are unavailable, label visual conclusions as hypotheses and describe the comparison that would resolve them. Keep PINs, passwords and identifying device details out of shared examples.

### Fit content before reducing size

- Give the name column the flexible width. Reserve the trailing controls first. Use `Text.PlainText` for external names, single-line elision for secondary detail and a way to distinguish similar truncated names before a destructive action.
- Measure the widest action label once per menu with `TextMetrics` in the rendered font. Share the width across rows, add button padding once and verify that adjacent actions stay in place as labels change.
- Let layouts size their immediate children through implicit sizes and `Layout.*` constraints. Use anchors inside an item that owns its geometry. Avoid circular dependencies between a parent's implicit size and a child's fill size.
- Under pressure, hide redundant metadata, move secondary controls to a second line or reveal them on selection. Keep primary actions, cancellation and error recovery reachable. Bound the scrolling region and check the combined height of all sections against the usable monitor area.
- Separate the visible mark from its hit area. Keep neighboring targets disjoint. Check the full control with a pointer at the edge, especially beside Forget.

## Use the theme by meaning

Use the palette and typography exposed by `Theme`. Validate the active palette after visual changes. Keep dimensions specific to one control local until a repeated design decision justifies a token.

| Role | Treatment |
| --- | --- |
| Base and controls | `background` for the panel, `surface` for controls, `border` for gentle division. Preserve a visible silhouette on light and dark wallpapers behind the transparent bar. |
| Text | `foreground` for names and instructions, `muted` for supporting context. Use weight, alignment and spacing to establish hierarchy even when these colors are close. |
| Interaction | `highlight` for hover or focus, `selected` for the active choice, `accent` for a small indicator, progress or focus cue. Keep a second cue when states overlap. |
| Feedback | Pair `red`, `yellow` or `green` with meaningful text or a recognizable mark. Avoid making every connected device compete with the focused action. |

Use 4.5:1 as a review target for ordinary text and 3:1 for essential control boundaries, glyphs and focus cues. Measure the final composited colors including parent opacity, blends and the actual backdrop. Recheck focused text over both `selected` and `highlight`. If error text has insufficient contrast, use a readable foreground with a red indicator. A faint decorative divider can remain subtle.

- **Type.** Use the theme’s smaller text sizes for metadata and row labels, its default size for primary content and larger sizes for glyphs, codes and emphasis. Reserve uppercase and letter spacing for short section labels. Preserve device names and SSIDs as supplied.
- **Spacing.** Choose from `Theme.spacing`. Use small gaps within a label and value pair, medium gaps between controls and larger gaps between groups. Set layout spacing explicitly. Count parent margins and child padding together.

## Pick the interaction model

Choose the control by what a click or key press commits. The examples below describe the current interaction models. Keep the target identifiable and recovery reachable when changing a flow.

- **One choice per row.** The whole row chooses the device. Keep the current default recognizable while the keyboard explores other rows.
- **Independent actions.** Separate identity, connection action, trust and removal. Clicking the name should never invoke a destructive action. Give every command a keyboard path, including icon-only actions.
- **Expandable choice.** Expand one row, reveal the focused editor in the viewport and distinguish open, password-protected and unsupported networks. Mask secrets initially, clear them on dismissal and refocus the appropriate field after failure.
- **Direct manipulation.** Keep a slider's value and handle synchronized while dragging. Distinguish a muted channel from zero volume. A toggle should reflect the confirmed state or visibly indicate a pending change. Keep right-click and wheel shortcuts supplementary.
- **Consent.** Separate pairing, one-service authorization and persistent trust. Explain scope before confirmation. Keep trust opt-in and revocable. Focus the input or safe dismissal initially. Never allow an incoming prompt to inherit an affirmative action from the previous one.

Change a shared primitive when the same behavior benefits its other consumers. Inspect them together. Verify keyboard activation when reusing a pointer-driven control in a focusable surface. For new controls, retain the appropriate Qt Quick Templates control's role, activation and checked or value behavior.

## States and keyboard paths

| Scenario | Observable result |
| --- | --- |
| Selected row gains focus | Selection remains visible. Focus adds a separate cue, such as a stronger outline. Moving focus leaves the selection unchanged. |
| Press, release or cancel | Give immediate local feedback. Only the intended control fires. A canceled press leaves no stale visual state. |
| Work in progress | Show what is happening on the affected row. Disable conflicting actions only. Waiting for a phone must leave unrelated devices usable. |
| Empty, offline or unavailable | Distinguish scanning, no results, radio off and missing hardware. Keep an available recovery action close to the explanation. |
| Automatic discovery | Keep the selected Wi-Fi editor and its draft when other networks appear or move. Clear secrets on cancellation, removal or a change of selection. Restore the prior discovery state on dismissal. |
| Bluetooth pairing | Prevent concurrent pairing attempts. Keep independent device actions usable and check for failure feedback after the dialog closes. |
| Failure, timeout or removal | Release pending controls and restore meaningful focus. Show input errors next to the field. Clear dismissed errors and surface recent failures that occurred while the menu was closed. |

- Give icon-only controls an `Accessible.name` that includes the action and target. Supply status or consequences through `Accessible.description` when useful. Keep the visible label and accessible state consistent. Avoid duplicate announcements of decorative glyphs.
- Exercise two complete cycles of Tab and Shift+Tab. In a single-choice list, check arrow navigation and activation with Space. In a row with multiple actions, verify that re-entry reaches the primary action before removal. Check that arrows followed by Tab still address the intended device.
- Check `activeFocus` on the actual control and `visualFocus` for keyboard-specific styling. A `FocusScope` can restore the last focused child. Before changing tab policy, inspect the active item after a second traversal and after model reorder or delegate destruction.
- Verify Escape, focus return, scrolling to an expanded field and recovery after the focused device disappears. Check that hidden or disabled actions cannot intercept input.

## Motion and rendering cost

Use `Theme.animation` for duration and easing. Prefer brief feedback for a press and a slightly longer transition for a state change. Keep states understandable without motion and respect reduced motion when available.

Animate a small child or its color when possible. Keep pointer tracking immediate. Reserve geometry changes for meaningful transitions and verify that other targets stay in place during a click.

Stop menu-specific work on dismissal. Preserve service operations and bounded feedback that must outlive a menu. Match update frequency to visible precision. Prefer simple delegates and bounded `ListView` instances for long collections. A `Repeater` inside a `Flickable` creates every item even when clipped. Profile a realistic large scan before changing the network view. Check for binding loops, repeated measurements, unnecessary layers and expensive effects on each monitor.

## Validate the direction

Use the applicable checks from `AGENTS.md`. Compare adjacent surfaces at the same output scale. Include a long name, a missing device, a busy action, a failed action and a successful retry where relevant. Check a narrow output and fractional scaling when available.

Judge the result against the original visual goal. Describe where attention lands, what became easier to distinguish or operate and any trade-off that remains. Separate observed behavior from predictions and identify untested paths. For implementation work, verify shared controls in their other contexts and check that the new composition still works without motion.
