---
name: flutter-flame-cozy-game
description: >-
  Design, draw, animate, and optimize 2D Cozy Cartoon Landscape games built with
  Flutter and Flame Engine. Use this skill whenever designing game screens,
  painting 2D objects or CustomPainter props, implementing UI/Flame animations
  and particle effects, or auditing 60 FPS performance and memory lifecycle.
---

# Flutter & Flame Cozy 2D Cartoon Game Skill

Guidelines and patterns for building responsive, tactile, 60 FPS 2D cozy cartoon
games in Landscape orientation (tailored for **PANTRY RESCUE**).

## 1. Landscape Cozy Layout & Thai Typography

- **Viewport Safety**: Always wrap screens in `SafeArea` and use `LayoutBuilder`
  + `FittedBox(fit: BoxFit.scaleDown)` for HUD bars and badges so compact
  phones (`568x320`, `640x360`) and tablets (`1024x600+`) never hit `RenderFlex overflow`.
- **Unobstructed Canvas**: Keep Flame HUD bars compact (`<= 48px`) and phase
  instruction bars slim when drag-and-drop gameplay is active on the canvas.
- **Readable Thai Typography**:
  - Use dark cocoa ink (`#3E2723`) on warm cream surfaces (`#FFFDF6` / `#FFF8E7`)
    for high contrast without harsh pure black.
  - Set `height: 1.35–1.50` on multi-line Thai educational copy so tone marks
    and upper/lower vowels never clip.
  - Guard single-line headers/labels with `maxLines: 1, overflow: TextOverflow.ellipsis`.
- **Material Ancestors**: Always wrap `ListTile` / `SwitchListTile` / `InkWell`
  in `Material(color: ..., shape: ...)` rather than colored `Container`s so ink
  splashes render cleanly and framework assertions never fire.

## 2. Tactile 3D Touch Buttons (Squash & Stretch)

Every interactive button should feel physical under the thumb:
1. **3D Lip & Depth Shadow**: Solid bottom shadow (`offset: Offset(0, 3), blurRadius: 0`)
   in a darkened border tone (`Color.lerp(bg, Colors.black, 0.24)`).
2. **Press Squash & Stretch**:
   - Wrap button body in `AnimatedScale(scale: pressed ? 0.94 : 1.0)` with
     `duration: Duration(milliseconds: 110)` and `curve: Curves.easeOutBack`.
   - Simultaneously translate down `2px` (`Matrix4.translationValues(0, pressed ? 2 : 0, 0)`)
     and compress shadow offset `(0, 3) -> (0, 1)`.
3. **Touch Targets**: Keep minimum interactive hit area `>= 44x44 dp` for thumbs.

## 3. Spring & Ease-Out Motion Curves

- **Button / Card Pop**: `Curves.easeOutBack` (`110–260ms`) for tactile bounce.
- **Reward / Star Reveal**: Staggered `TweenAnimationBuilder<double>` using
  `Curves.elasticOut` (`350ms + index * 160ms`).
- **One-Shot Shimmer Sweep**: Use a finite `AnimationController` (`~680ms`) that
  runs once on mount or `triggerKey` change—avoid infinite background tickers so
  battery stays cool and `pumpAndSettle()` in tests never stalls.
- **Drag-Return Physics**: When a dragged Flame token misses a drop station,
  smoothly lerp `position += (homePosition - position) * (dt * 14).clamp(0, 1)`.

## 4. Multi-Layer CustomPainter (Light, Shadow & Silhouette)

Draw 2D cartoon props and ingredients in 5 clear depth layers so visuals look
hand-crafted even before final PNG sprites arrive:
1. **Contact Shadow**: Soft translucent oval/rounded shadow beneath the object
   (`Colors.black.withValues(alpha: 0.14–0.22)`).
2. **Silhouette Base Fill**: Warm saturated cartoon fill (never muddy grey).
3. **Inner Depth / Shading**: Offset inner rim or secondary tone for volume.
4. **Specular Highlight**: Crisp white highlight arc/streak (`alpha: 0.35–0.65`,
   `StrokeCap.round`) on upper-left edge to simulate cozy studio lighting.
5. **Bold Cartoon Outline & State Cues**: `2.0–3.0px` wood-brown outline
   (`#5D4037`), plus distinct non-text-spoiler visual cues (e.g., mold spots,
   stink waves, bulging container arcs) only when needed.

## 5. Flame Particle Effects & Juice

Add crisp feedback without bloating memory:
- **Drop / Success Burst**: Spawn `ParticleSystemComponent` using `AcceleratedParticle`
  and `CircleParticle` (6–10 warm yellow/green sparkles, `lifespan: 0.45–0.65s`).
- **Rising Floating Badges**: Auto-remove `FeedbackEffectComponent` when
  `_elapsed >= duration` and unregister via `onFinished` callback.
- **Hover Glow**: Inflate station border halo and animate bin lids slightly open
  (`canvas.rotate(-0.28)`) while a dragged item hovers over a valid target.

## 6. 60 FPS Performance & Zero-Leak Memory Lifecycle

- **Never Layout Text Inside `render()`**: Instantiate and call `.layout()` on
  `TextPainter` once in constructor or `onLoad()`, then reuse it every frame.
- **Cancel Timers on Pause & Dispose**: Cancel periodic `Timer`s inside `pause()`
  and `dispose()`, and pause the game via `WidgetsBindingObserver` when app
  lifecycle enters `paused` / `inactive` / `hidden`.
- **Idempotent Flame `cleanup()`**:
  1. Guard with `_isCleanedUp` boolean.
  2. Call `pauseEngine()`.
  3. Cancel all `StreamSubscription`s and `removeListener(...)` on controllers.
  4. Clear tracked phase components, active effects, and call `removeAll(children.toList())`.
  5. Invoke `flameGame.cleanup()` **before** `controller.dispose()` in screen `dispose()`.
