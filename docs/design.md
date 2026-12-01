# Design notes

## Intent

A clothing store wants shoppers to browse its range the way people browse dating profiles: one item at a time, with a quick yes/no. Swiping should feed straight into buying, with filters so shoppers only see what's relevant to them (e.g. Men's trousers). Brand colours: crimson and white.

## Decisions

| Decision | Choice | Why |
| --- | --- | --- |
| Starting point | Fork of `alejandro-piguave/TinderCloneSwiftUI` (MIT), history kept | Requested; keeps attribution. |
| What we kept | Card stack, drag-to-swipe, button-driven swipes, LIKE/NOPE stamps, photo paging | The parts that make it feel like Tinder. |
| What we removed | Google sign-in, Firebase, dating profiles, matches, chat, Tinder logo, celebrity photos | Dating-specific. Firebase was pinned to a 2022 development branch and needed the original author's config file. |
| Right swipe | Saves to **Wishlist** | Low commitment, like a "like". |
| Buying from the deck | **Bag** button opens a size picker, then the card flies into the bag | Clothing needs a size before it can go in the bag. |
| Checkout | Bag → delivery details → delivery speed → payment method → confirmation → order history | Requested by the store. |
| Payments | `PaymentService` protocol with a demo implementation (no money moves, no card data collected) | Real card payments need a provider and a server; swapping in Stripe later touches one file. |
| Catalogue | Bundled `catalog.json` behind a `ProductRepository` protocol | Runs immediately with no backend; a real store API plugs in later. |
| Missing photos | Drawn artwork (SF Symbols, custom trousers shape) in the product's colour | The demo photo source has no trousers or outerwear. |
| Department filter | All / Men / Women, with unisex items in both | A shopper picking "Men" expects unisex pieces too. |
| Appearance | Light mode only | The brand is crimson on white. |
| Platform | SwiftUI, iOS 18+, no third-party packages | Modern APIs (Observation, Tab API, newer SF Symbols) and nothing to install. |

## Approaches considered for the backend

1. **Bundled demo catalogue + protocols (chosen).** Works offline and out of the box; real backend is a later swap.
2. **Keep Firebase.** Would need a Firebase project and config file before the app could even launch, plus a rewrite of the outdated SDK pin.
3. **Shopify Storefront API.** Best fit if the store already sells on Shopify; a natural next `ProductRepository`.
