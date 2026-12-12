---
title: "Liquid Glass Impeller GPU & Normal-mode guardrails"
author: Mahesh-viprata
date: 2026-12-12
branch: IOS_UI
id: l-a3298d6f
scope: repo
status: active
src: agent
touches:
  - lib/core/widgets/finroute_glass.dart
  - lib/core/widgets/aurora_widgets.dart
  - lib/core/theme/app_colors.dart
  - lib/features/ledger/presentation/screens/ledger_shell_screen.dart
---

Hardware profiling on Moto G32 (Adreno 610, Impeller Vulkan) ruled out several glass implementations: (1) Never use ImageFilter.compose(blur + ColorFilter.matrix) inside BackdropFilter — ColorFilter has infinite coverage and forces full-screen offscreen subpasses every frame (~55-66ms). Keep finRouteGlassFilter as pure ImageFilter.blur(TileMode.clamp) and reserve live BackdropFilter strictly for FloatingGlassDock (sigma: 6) and modal sheets/dialogs; do not wrap Scaffold in BackdropGroup or blur Normal mode's opaque dock. (2) Impeller does not raster-cache RepaintBoundary, so FinRouteGlassBackdrop must bake its sculpted monochrome titanium ribbons once into a GPU ui.Image via Picture.toImageSync (0.15ms vs ~35ms). (3) Avoid BlurStyle.outer shadows and redundant nested canvas.clipRRect inside LiquidGlassOpticalPainter (outer ClipRRect already clips). (4) Keep Normal Light/Dark untouched and use monochrome Apple Titanium waves (never rainbow aurora or flat uniform backgrounds) in Liquid Glass.
