# I Was There — App icon prompt for AI generation

Use the text below with an AI image/icon generator (e.g. DALL·E, Midjourney, Ideogram, or Cursor’s image generator). For best results, request **square output** (e.g. 1024×1024) so you can crop to Android adaptive icon layers.

---

## Prompt (copy-paste)

**App icon, Android only. A single location pin (map-marker shape) as the only main subject. Rounded square frame; the pin is centered and fills most of the frame with comfortable padding. Slightly 3D style: soft drop shadow and subtle bevel or highlight so the pin has gentle depth, similar in polish to Google Maps, YouTube, or Google Drive app icons—clean, recognizable, no gimmicks. The pin is solid green, color hex #0D9488 (teal-green). No people, no text, no letters, no map. Transparent background. Minimal and serious mood; one clear idea with a bit of detail (e.g. a small circular base or a soft highlight on the pin). Flat shading with one main highlight for depth. Vector-style or high-resolution raster, suitable for 48dp to 192dp Android icon sizes.**

---

## Short variant (if the tool has a tight character limit)

**Android app icon: one green (#0D9488) location pin, centered in a rounded square, slightly 3D with soft shadow and subtle highlight. Transparent background. Minimal, serious, no people or text. Style like Google Maps / Google Drive icons.**

---

## Spec summary (for manual export)

| Item | Value |
|------|--------|
| **Subject** | Single location pin (map marker) |
| **Shape** | Rounded square (icon bounds) |
| **Style** | Slightly 3D, soft shadow, one subtle highlight |
| **Color** | Green `#0D9488` (solid) |
| **Background** | Transparent |
| **Mood** | Minimal, serious |
| **Detail** | Medium—one clear idea, a bit of depth |
| **Avoid** | People, text, map, gradients |
| **Reference** | Google Maps, YouTube, Google Drive (clean, professional) |
| **Platform** | Android (optimize for 48dp–192dp) |

---

## After generation

1. Export at **1024×1024** or larger.
2. Use Android’s [adaptive icon](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive) guidelines: you may need a **foreground** layer (the pin with transparency) and a **background** layer (single color or simple shape) for different device masks.
3. Generate **mdpi** (48×48), **hdpi** (72×72), **xhdpi** (96×96), **xxhdpi** (144×144), **xxxhdpi** (192×192) from the master asset.
