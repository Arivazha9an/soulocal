# SouLocal — Home / Store Listing Module

## What's in here

```
lib/
  models/
    store.dart                  Store, StoreCategory, PromoBanner models
  data/
    local_store_repository.dart Single source of truth for all store/category/promo data
  widgets/
    home_header.dart            Deliver-to address, notifications, profile avatar
    premium_search_bar.dart     Large search field ("Search stores, products...")
    category_card.dart          CategoryCard + horizontal CategoryList rail
    promo_carousel.dart         Auto-rotating local promo banners
    store_card.dart             Premium StoreCard, fully data-driven
    section_header.dart         "Nearby Stores" / "See all" header
    home_state_widgets.dart     Skeletons + empty/error states
    micro_animations.dart       FadeSlideIn / BouncyCount (reference copy)
  screens/
    home_screen.dart            The Home screen, wiring everything together
    search_screen.dart          Dedicated Search UI (reads from the repository)
    profile_screen.dart         Placeholder profile destination
  theme/
    app_theme.dart              AppColors / AppTheme (reference copy)
```

## Integration notes

- **`theme/app_theme.dart` and `widgets/micro_animations.dart`** already exist
  in the SouLocal codebase (they're imported by the original `home_screen.dart`
  you shared). They're included here only as reference/fallback — drop them
  only if your project doesn't already define `AppColors`, `FadeSlideIn`, and
  `BouncyCount`. Otherwise just keep using your existing versions; the rest of
  this module only relies on the same public API (`AppColors.primary`,
  `AppColors.primaryDark`, `AppColors.accent`, `AppColors.danger`,
  `AppColors.textMuted`, `AppColors.bg`).
- **`screens/product_listing_screen.dart`, `cart_screen.dart`,
  `notifications_screen.dart`, `orders_screen.dart`** are assumed to already
  exist per your original file (unchanged, just re-imported).
- Add `provider` to `pubspec.yaml` if not already present (already used by
  your original `home_screen.dart`).
- Store images currently point at Unsplash URLs as stand-ins for "local
  assets" — swap `Store.imageUrl` / `Store.logoUrl` in
  `local_store_repository.dart` for real asset paths
  (e.g. `assets/images/pazhamudir.png`) whenever you have them; `StoreCard`
  already falls back gracefully to a themed icon if an image is null or
  fails to load.

## Data flow (no hardcoded store data in widgets)

`LocalStoreRepository` is the **only** place store, category, and promo data
live:

- `fetchStores()` — simulates a network call, returns a `StoreLoadResult`
  with status `loading` / `loaded` / `empty` / `error` so the Home screen can
  render the right UI state without guessing.
- `getCategories()` / `getPromoBanners()` — feed `CategoryList` and
  `PromoCarousel`.
- `filterStores({category, query})` — used by `HomeScreen` and
  `SearchScreen` to combine category-chip and search-bar filtering.

Every widget (`StoreCard`, `CategoryCard`, `PromoCarousel`, `HomeHeader`)
takes its content purely as constructor parameters — none of them import or
reference the repository directly, which keeps them reusable and testable.

## States implemented

| State | Where |
|---|---|
| Loading | `StoreCardSkeleton`, `CategoryRailSkeleton`, `PromoCarouselSkeleton` while `fetchStores()` resolves |
| Loaded | Normal `StoreCard` list, filtered live by category + search |
| No stores (filter/search yields zero) | `NoStoresState` with a "Clear filters" action |
| Closed stores | Rendered dimmed (60% opacity) in `StoreCard`, with a red "Closed" badge showing `statusNote` (e.g. "Opens 7:00 AM") instead of being hidden |
| Error | `StoreErrorState` with a "Retry" button calling `fetchStores()` again — trigger by calling `_loadStores(simulateError: true)` |

## Required stores (seeded in `local_store_repository.dart`)

1. Pazhamudir Store — Groceries
2. Pharmacy — Pharmacy
3. Nama Covai Mutton Shop — Meat (seeded as currently **closed**, to
   demonstrate the closed-store state)
4. Electrical & Gadgets Store — Electrical
5. Milk Store — Milk
