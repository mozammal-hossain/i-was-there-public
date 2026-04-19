# I Was There — Color palette

Palette derived from the app logo: **green location pin** (`#0D9488`). Vibrant, minimal; warm off-white and warmer dark backgrounds; warm grays. Secondary brand color (amber) for accent.

## Brand

| Name        | Hex       | Use |
|------------|-----------|-----|
| **Primary** | `#0D9488` | Logo green. CTAs, FAB, selected states, key UI, focus borders |
| **Primary light** | `#14B8A6` | Lighter teal for subtle backgrounds, hover, highlights |
| **Primary tint** | `#F0FDFA` | Very light green for large tinted areas (e.g. onboarding) |
| **On primary** | `#FFFFFF` | Text and icons on primary (buttons, FAB) |
| **Secondary** | `#F59E0B` | Second brand color. Links, secondary CTAs, accent chips |
| **On secondary** | `#1C1917` | Text and icons on secondary (dark for contrast on amber) |

## Backgrounds

| Name        | Hex       | Use |
|------------|-----------|-----|
| **Bg warm light** | `#FDFCFB` | Light mode scaffold (warm off-white) |
| **Bg dark** | `#1C1917` | Dark mode scaffold (warmer dark) |
| **Card dark** | `#292524` | Dark cards/sheets |
| **Background dark** | `#1A1612` | Darkest areas (headers, full-screen dark) |

## Neutrals (warm grays)

| Name        | Hex       | Use |
|------------|-----------|-----|
| **Neutral dot** | `#E7E5E4` | Inactive/empty (e.g. calendar), borders — light |
| **Neutral dot dark** | `#78716C` | Inactive/empty, secondary text — dark |
| **On surface (light)** | `#1C1917` | Primary text on light background |
| **On surface (dark)** | `#E7E5E4` | Primary text on dark background |
| **On surface variant** | `#57534E` / `#A8A29E` | Secondary text (light / dark) |

## Semantic

| Name    | Hex       | Use |
|---------|-----------|-----|
| **Success** | `#0D9488` | “Present”, sync success (same as primary) |
| **Error**   | `#B91C1C` | Errors, destructive actions |

## In code

- **Theme:** `lib/core/theme/app_theme.dart` — `AppColors` and `buildAppTheme()`.
- Use `AppColors.primary` (and `primaryLight` / `primaryTint` where needed); use `Theme.of(context).colorScheme.primary` when you want theme-aware primary.
- Use `AppColors.secondary` and `AppColors.onSecondary` for accent/secondary actions.
- Buttons/FAB on primary use white (`AppColors.onPrimary`).
- Prefer `AppColors.neutralDot` / `AppColors.neutralDotDark` for dividers and inactive states instead of hardcoded hex.
