# DESIGN.md — ScanDish visual design system (as built)

> Status: Phase 0 audit. This documents the **approved existing design**. It is not a
> redesign brief. Any change must be scoped, justified, and reviewed against these
> rules. Source of truth for code: `lib/core/config/app_theme.dart` and the feature
> screens.

---

## 1. Design direction

The UI is a warm, editorial "Japandi" food experience: calm neutral surfaces, a deep
teal brand color, a warm amber accent, serif display type, and generous photography.
It should feel like a premium consumer product, not a dashboard.

Principles to preserve:

1. **Photography first.** Food images are the hero; chrome stays quiet.
2. **Warm neutrals.** Off-white and soft stone backgrounds, charcoal text.
3. **One brand color.** Teal carries actions and selection; amber is a rare accent.
4. **Editorial type pairing.** Playfair Display for headings, Nunito for UI/body.
5. **Soft geometry.** Large radii, near-flat surfaces, shadows only for lift.
6. **Calm motion.** Short, purposeful transitions; no decorative loops on content.

Explicitly avoid: purple/AI gradients, glassmorphism stacks, random accent colors,
cards inside cards, emoji as UI icons, crowded dashboards, and whole-app redesigns.

---

## 2. Color tokens

Defined in `AppTheme`:

| Token | Hex | Usage |
| --- | --- | --- |
| `primaryTeal` | `#006971` | Primary actions, active nav, links, brand headings |
| `primaryTealContainer` | `#00A9B6` | Scanner accents, check icons, highlights |
| `onPrimary` | `#FFFFFF` | Text/icons on teal |
| `backgroundLight` | `#FCF9F8` | Scaffold background |
| `surfaceLight` | `#FCF9F8` | App bar / base surface |
| `surfaceContainerLow` | `#F6F3F2` | Inputs, secondary chips, inset tiles |
| `surfaceContainerLowest` | `#FFFFFF` | Cards, sheets, raised surfaces |
| `surfaceContainerHigh` | `#EBE7E7` | Inactive progress track, dividers |
| `textPrimary` | `#111111` | Headings and body |
| `textSecondary` | `#666666` | Supporting copy, inactive icons |
| `outline` | `#6D797B` | Borders where needed |
| `outlineVariant` | `#BCC9CB` | Hairlines, disabled outlines |
| `accentOrange` | `#FFB84D` | Chef insight, premium, active timer, progress |
| `softRed` | `#FF6B6B` | Favorites, destructive actions, alerts |

Observed contrast (light theme):

- `textPrimary` on background: ~18:1 — pass.
- `textSecondary` on background: ~5.4:1 — pass for body.
- `primaryTeal` on white: ~6.6:1 — pass.
- White on `primaryTeal`: ~6.6:1 — pass.
- `accentOrange` as text on white: ~1.8:1 — **fails**; use amber only as a fill,
  border, or icon, with dark brown text on top.
- 10–11 px secondary labels are below comfortable mobile reading size even when
  contrast passes.

### Dark theme tokens (Phase 2, as built)

Implemented as `AppColors` (`ThemeExtension`) in `lib/core/config/app_theme.dart`.
All widgets read `context.appColors.<token>`, so one token name resolves per theme.
Dark values keep the light hue relationships (warm neutrals, teal brand, amber accent)
and lift surfaces as they rise instead of inverting.

| Token | Dark hex | Usage |
| --- | --- | --- |
| `primaryTeal` | `#7ADCE2` | Actions, active nav, links, app-bar titles |
| `primaryTealContainer` | `#2FC2CE` | Confirmation icons, highlights |
| `onPrimary` | `#00363A` | Text/icons on teal fills |
| `background` / `surface` | `#151110` | Scaffold and app bar |
| `surfaceContainerLow` | `#211C1B` | Inputs, inset tiles |
| `surfaceContainerLowest` | `#292322` | Cards, sheets, raised surfaces |
| `surfaceContainerHigh` | `#352E2D` | Dividers, inactive track |
| `textPrimary` | `#F4EFEA` | Headings and body |
| `textSecondary` | `#B5ACA6` | Supporting copy |
| `outline` / `outlineVariant` | `#8C9698` / `#4B5354` | Borders, hairlines |
| `accentOrange` | `#FFC46B` | Chef insight, premium, timer |
| `softRed` | `#FF8F8F` | Favourites, destructive actions |

Verified contrast (`test/dark_theme_test.dart`): body text ≥ 7:1, secondary text and
Brand teal ≥ 4.5:1 on every dark surface, `onPrimary` on teal ≥ 4.5:1.

Theme selection lives in `themeModeProvider` (System / Light / Dark) and is exposed in
Settings → Appearance. The choice is session-scoped until Hive persistence (Phase 3).

---

## 3. Typography

Fonts loaded via `google_fonts` at runtime:

- **Playfair Display** — display and section headings.
- **Nunito** — body, labels, buttons, UI copy.

Scale from `AppTheme.lightTheme.textTheme`:

| Style | Font | Size | Weight | Notes |
| --- | --- | --- | --- | --- |
| `displayLarge` | Playfair Display | 40 | 800 | Splash wordmark (used at 36) |
| `headlineLarge` | Playfair Display | 32 | 700 | Screen titles (auth at 28) |
| `headlineMedium` | Playfair Display | 24 | 600 | Section headings (often 18–22 in screens) |
| `titleLarge` | Playfair Display | 20 | 600 | Card titles |
| `bodyLarge` | Nunito | 18 | 400 | Intro copy |
| `bodyMedium` | Nunito | 16 | 400 | Default body |
| `labelLarge` | Nunito | 14 | 600 | Buttons, links |
| `labelSmall` | Nunito | 12 | 500 | Metadata |

Observed conventions:
- Screen/app-bar titles are 20 bold teal (`appBarTheme.titleTextStyle`).
- Section headings are frequently overridden to 18–22 with `FontWeight.w700/w800`.
- Metadata is 10–12 px in `textSecondary`.
- Headings use tight tracking (`-0.01` to `-0.03`) at large sizes.
- Body line height is 1.4–1.55.

Rule: use the theme scale; do not introduce a new font family or arbitrary size
without updating this document.

---

## 4. Shape, spacing, elevation

### Radii

| Element | Radius |
| --- | --- |
| Buttons, inputs | 18 |
| Cards (hero recipe, forms) | 28 |
| Dialogs | 32 |
| Bottom sheets | 28 (scanner), 32 (onboarding) |
| Bottom navigation top corners | 16 |
| Chips / pills | 999 |
| Images inside cards | 12–24 |
| Small tiles / inputs in dense forms | 12–16 |

### Spacing

- Page horizontal padding: **20**.
- Page vertical padding: **16**.
- Section gap: **28–32**.
- Card inner padding: **12–24** (16 typical).
- Grid gutter: **16**.
- Chip gap: **8–12**.
- Base rhythm: multiples of 4; dominant values 8/12/16/20/24/28/32.

### Elevation

- Surfaces are flat white on warm off-white.
- Cards use `BoxShadow(color: black 3–4%, blur 15–40, offset (0, 4–20))`.
- Primary buttons: no shadow by default; hero CTA may use 4–10 elevation with a teal
  or black tint.
- Bottom nav: upward shadow, blur 24, 4% black.

Avoid heavy Material elevation and dark drop shadows.

---

## 5. Component patterns

### Buttons
- `ElevatedButton`: teal fill, white label, **56 px** min height, 18 radius, 14/600.
- `OutlinedButton`: transparent/white fill, `outlineVariant` border, 56 px, 18 radius.
- `TextButton`: teal label, used for "See all", "Clear All", inline actions.
- Circular icon actions: 32–48 px, white/teal, used on images and chat send.

### Inputs
- Filled `surfaceContainerLow`, no border at rest, 18 radius, 20/18 padding.
- Focus: 2 px teal border.
- Hint: Nunito 16, `textSecondary`.
- Search uses a leading search icon and optional clear action.

### Chips
- Pill shape, 12 px label, 600 weight.
- Selected: teal at 8–15% fill, teal text, subtle teal border.
- Unselected: white or `surfaceContainerLow`, secondary text.
- No checkmark (`showCheckmark: false`).

### Cards
- White, 24–28 radius, 3–4% shadow, no border.
- Recipe card: full-bleed image, tag pill, title, 1–2 line description, time/rating.
- Horizontal carousel card width **280**, image **180**.
- Discover grid: 2 columns, aspect **0.72**, 16 gutter.

### Navigation
- Custom bottom bar with five items: Home, Discover, center Scan FAB (48 px teal
  circle), Community, Profile.
- Active item: teal icon + 11 px bold label inside a teal 8% pill (20 radius).
- Inactive: secondary icon + 11 px medium label.
- Scanner, recipe detail, premium, settings, notifications are pushed full-screen.

### Feedback
- Loading: centered `CircularProgressIndicator` in teal.
- Success: `AlertDialog` with a short confirmation and one primary action.
- Errors: inline red text in auth forms; snackbars elsewhere.
- Haptics: none currently.

---

## 6. Screen inventory

| Screen | Purpose | Notable layout |
| --- | --- | --- |
| Splash | Brand moment | Centered custom-painted lens logo, 1.8 s scale/fade, auto-advance |
| Onboarding | 3 value props | Full-bleed image card, top progress bar, bottom sheet with indicators + CTA |
| Login | Sign in | Logo, form card, Google, guest, sign-up link |
| Register | Create account | Form card, name/email/password |
| Forgot password | Reset | Form card, success state |
| Home dashboard | Discover + scan CTA | Greeting, scan CTA, category chips, trending carousel, recommended list, chat FAB |
| Discover | Search/browse | Search field, filter chips, 2-column grid, empty state |
| Scanner | Capture | Simulated camera, focus brackets, scan line, detected chips, shutter, find recipes |
| Scan results | AI output | Detected ingredients with match %, dishes, sauces, missing items |
| Recipe detail | Cook | 320 px hero, stat tiles, chef insight, tools, ingredients, steps, timer |
| Upload recipe | Create | Cover placeholder, details, ingredients list, step builder, publish |
| AI chat | Chef assistant | Bubbles, typing indicator, suggestion chips, input bar |
| Premium | Paywall | Abstract circles, feature list, two plan cards, CTA, legal links |
| Profile | Account | Avatar card, stats, shortcuts |
| Settings | Preferences | Diet dropdown, allergy chips, notification switches, save |
| Notifications | Inbox | Read/unread cards, mark all read, empty state |

---

## 7. Motion

| Interaction | Duration / curve |
| --- | --- |
| Bottom-nav selection | 250 ms `AnimatedContainer` |
| Onboarding indicator | 350 ms |
| Onboarding page change | 400 ms `easeInOut` |
| Splash logo | 1800 ms `easeOutBack` + fade |
| Scanner line | 3000 ms repeat reverse, `easeInOut` |
| Chat auto-scroll | 300 ms `easeOut` |
| Onboarding copy switch | 300 ms `AnimatedSwitcher` |

Rules: motion explains state change, never blocks input, and respects
`MediaQuery.disableAnimations` once accessibility work begins.

---

## 8. Imagery

- Style: natural-light, overhead or 45°, shallow depth of field, warm neutrals,
  fresh herbs and ceramic/wood surfaces.
- Usage: full-bleed hero (320), carousel (180), feed (200), thumbnail (96).
- Implemented (Phase 3) with bundled project-owned assets under
  `assets/images/` (recipes, scanner stand-in, cover placeholder). See ADR-020.
  The generated photos follow this style: natural light, warm neutrals, ceramic and
  wood surfaces, shallow depth of field.
- `AppImage` provides a neutral placeholder while an image loads and a photo icon on
  failure, for both asset and network paths.

---

## 9. Iconography

- Material Icons (`Icons.*`) at 14–28 px.
- Teal for active/positive, secondary for neutral, red for destructive/favorite,
  amber for premium/insight/timer.
- Icon-only controls must have `tooltip` or `Semantics` label.
- No emoji as an icon. Emoji currently appear in body copy and dialogs; remove them
  during Phase 2 copy cleanup, not as part of a redesign.

---

## 10. State coverage

| State | Current | Required |
| --- | --- | --- |
| Loading | `LoadingState` (spinner + message) on home rows, discover, community, scan results, chat | Skeleton/shimmer for lists in Phase 3/4; keep spinner for actions |
| Empty | `EmptyState` on discover (with clear-filters action), trending, recommendations, community, chat | Persisted favourites/scans also get empty copy |
| Error | `ErrorState` with retry on home rows, discover, community, scan results, chat | Real Worker error codes map into these views in Phase 5 |
| Offline | `AppImage` placeholder on image failure; error copy asks the user to check the connection | Cached catalogue + offline banner in Phase 3 |
| Disabled | Buttons during submit | Ensure contrast and semantics |
| Success | Dialogs/snackbars | Keep, standardize |

Shared state widgets live in `lib/core/ui/state_views.dart`.

---

## 11. Accessibility findings (Phase 0)

- **Fixed in Phase 2:** metadata floor is now 12 px (21 sites raised); icon-only
  buttons carry tooltips/`Semantics`; bottom navigation and the scanner flash,
  shutter and gallery controls have button roles and labels; favourite targets are
  48 dp; dark theme exists with tested contrast.
- **Still open:** the scanner uses absolute positions tied to screen height, so very
  large text on short screens can still collide (Phase 4 with real capture UI).
- **Still open:** amber as text on light surfaces stays prohibited; use it as a fill
  or icon with dark text.
- **Still open:** no reduced-motion handling; no persistent form labels in a few
  forms.

These are scoped fixes, not a redesign.

---

## 12. Do / don't for future work

**Do**
- Reuse the documented palette, type scale, radii, and spacing.
- Keep page padding at 20 and section rhythm at 28–32.
- Use one primary action per screen.
- Preserve the bottom navigation and existing route names.
- Add loading, empty, error, and offline states with every new async surface.
- Verify on a 360 dp phone, a 412 dp phone, and a tablet width.

**Don't**
- Introduce gradients, glass panels, or new accent colors without an ADR.
- Nest cards inside cards.
- Use emoji as icons.
- Change the brand type pairing or add a third family.
- Redesign approved screens as part of an unrelated task.
- Hardcode new remote image URLs.
