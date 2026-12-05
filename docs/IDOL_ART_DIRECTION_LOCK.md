# Idol art direction — LOCKED

**Owner-approved: 2026-12-03. Applies to the three-chapter demo and all production agents.**
Source: owner relayed the author's corrected physical description, approved the flat-top concept, retained the first Lovecraftian concept as a backup, and approved the art direction below. This is a deliberate game adaptation override of the manuscript and earlier design's winged/tentacled idol. Preserve the source novella unchanged. In a conflict, this file controls idol appearance and its presentation; other approved game rules remain in force. No changes to this lock without explicit owner approval.

## Mandatory physical design

| Property | Dormant | Manifested |
|---|---|---|
| Shape | Straight circular cylinder | Straight circular cylinder |
| Height | 8 in / 0.2032 m | 8 ft / 2.4384 m |
| Circumference | 3 in / 0.0762 m | 2 ft / 0.6096 m (working interpretation of “around”) |
| Diameter | 0.955 in / 0.02426 m | 7.64 in / 0.19404 m |
| Top and base | Flat planar circular faces | Flat planar circular faces |

No domed or rounded cap, taper, pedestal, wings, tentacles, eyes, face, limbs, biological anatomy, ornament, or glowing runes. Same design language and material, not a uniform scale transformation: height increases 12x and circumference 8x. Dimensions control over concept-render proportions. Use the flat-top version as the sole canonical asset. The author specified black, smooth, round and faintly inscribed; exact stone-like material/shader, microscopic wear and inscription layout are implementation choices, not additional lore. Use near-black, matte to low sheen, extremely shallow age-worn inscriptions barely visible under close inspection or grazing light; no bright metallic trim or readable exposition.

## Creative direction

Plain form, impossible meaning. Lovecraft: cosmic indifference, unexplained significance, dread by implication. H. R. Giger: tactile, claustrophobic industrial/organic atmosphere and oppressive framing, not anatomy or biomechanical ornament on the pillar. M. C. Escher: impossible perspective, contradictory spatial relationships, subtle recursive architecture around the idol, not deformation of the pillar. These are broad inspirations for original work, not instructions to reproduce specific artwork. Keep Kaspar Station's established industrial decay, amber night cycle and practical wayfinding. Use lighting, stillness, sound, scale, framing and environmental distortion to suggest an object reality should not contain. Keep navigation legible and performance within existing Deck budgets.

## Gameplay integration

The idol never visibly moves, grows, rotates, unfolds or morphs. Change position and size only between stills, when fully occluded, or during opaque cuts; retain the non-flashing mode. Do not add combat, boss mechanics, or additional lore. Reframe earlier wing/tentacle-specific take sequences as silhouettes, impossible position/scale, cutaways, silence and aftermath. Preserve scripted story beats, proximity/notice mechanics, missing time, the stalker tension director, the dissonant flute voice, and the approved three-chapter sequence. No gore or playable/shown self-harm. Do not invent a mechanism for how the pillar kills. Keep original dialogue where compatible. Record the visual adaptation in docs/story/ADAPTATION.md.

## Asset implementation and QA

- M2-2: design two static pillar states with a shared original material; correct dimensions in Godot meters; reference through assets/asset_table.gd; provenance in assets/LICENSES.md. Use simple efficient cylinder geometry, flat caps, subtle inscription texture/normal detail. No requirement for paid assets or API costs.
- M1-5, M2-5, M2-9: test that position, rotation and scale never change while visible; cover normal and reduced-flash opaque-cut modes.
- M3-1, M3-4, M3-6, M3-7: replace wing/unfolding/face/tentacle cues in scripts, stills, chase and presentation with canonical pillar cues; preserve outcomes.
- M4 art and final QA: inspect actual renders of both states; verify flat caps, dimensions, material, subtle inscriptions, no anatomy, readable silhouette and controller accessibility. Verify current-head test evidence per pipeline. No visual/runtime completion claim from documentation alone.
- Design/build/QA/release agents must read this lock at run start. If an earlier spec, asset or PR conflicts, flag and correct through the normal review process before accepting idol-related work. Preserve existing milestone IDs and scope; this lock is not a STOP instruction.

## Backup (non-canonical, reserve with narrow perceptual exception)

The first Lovecraftian concept is retained as a reserve: a bronze-black winged totem with a coiled tentacle face, folded wings in dormant form, expansive architectural wings when manifested. Owner decision 2026-12-04: the optional player-facing Perceptual Anomalies toggle is required to ship in the demo, Off by default. Only a static nonphysical peripheral impression or impossible perceptual shadow may evoke the reserve concept, per `docs/PERCEPTUAL_ANOMALIES.md`. It is not a second physical form, cannot replace or animate the canonical pillar, and may not be used in ordinary gameplay, scripted stills, story canon, or direct inspection. All original physical dimensions, visibility, accessibility and presentation invariants remain binding. The reserve is a concept description, not an approved game asset. The earlier concept images remain separate from this textual lock unless explicitly imported later.
