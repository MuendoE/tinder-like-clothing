# Tinder-like Clothing

A swipe-to-shop iPhone app for a clothing store. Shoppers swipe through products one card at a time: **right to save** an item to their wishlist, **left to pass**, or tap the **bag** button to add it straight to their bag in their size. Filters narrow the deck to Men, Women, or a category like Trousers or Accessories, and a checkout flow turns the bag into an order.

Built in SwiftUI with a crimson (`#DC143C`) and white theme. Prices are in South African rand (e.g. R549.99). The demo storefront is called **Crimson Closet**, a placeholder name you can change in one line.

<p float="left">
  <img src="docs/screenshots/discover.png" width="200" alt="Swipe deck">
  <img src="docs/screenshots/product.png" width="200" alt="Product details">
  <img src="docs/screenshots/bag.png" width="200" alt="Bag">
  <img src="docs/screenshots/checkout.png" width="200" alt="Checkout">
</p>

## Features

| Screen | What it does |
| --- | --- |
| **Discover** | Swipeable card stack with *WANT* / *PASS* stamps, tap the left/right of a photo to flip through images, undo the last swipe, haptics. |
| **Filters** | All / Men / Women (unisex shows under both) plus Tops, Trousers, Dresses, Outerwear, Shoes, Accessories. |
| **Product details** | Photo gallery, description, colour, size picker, add to bag, save to wishlist. |
| **Wishlist** | Grid of everything you swiped right on. |
| **Bag** | Quantity stepper, swipe to delete, free-delivery progress nudge. |
| **Checkout** | Contact and delivery details (saved for next time), Standard / Express delivery, payment method, order summary. **Demo mode: no payment is taken and no card details are collected.** |
| **Orders** | Order history with full order details. |

Swipes, wishlist, bag, orders and the last-used delivery details are saved on the device, so they survive app restarts.

## Requirements

- Xcode 16 or newer (built and tested with Xcode 27.2)
- iOS 18 or newer
- No third-party dependencies, no Firebase, no accounts required

## Run it

1. Open `TinderLikeClothing.xcodeproj` in Xcode.
2. Pick an iPhone simulator and press **Run** (⌘R).

To start with an empty wishlist, bag and deck, add `--reset-state` under *Scheme ▸ Edit Scheme ▸ Run ▸ Arguments*.

Run the tests from Xcode (⌘U) or the command line:

```bash
xcodebuild test -project TinderLikeClothing.xcodeproj -scheme TinderLikeClothing -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Make it your store

| To change | Edit |
| --- | --- |
| Store name, currency (rand by default), delivery fees (R99 standard, R199 express), free-delivery threshold (R750) | `TinderLikeClothing/App/StoreConfig.swift` |
| How prices are written ("R2,699.99") | `TinderLikeClothing/Models/Money.swift` |
| Home-screen name and bundle ID | Project build settings: `INFOPLIST_KEY_CFBundleDisplayName`, `PRODUCT_BUNDLE_IDENTIFIER` |
| Colours, buttons | `TinderLikeClothing/Common/Theme.swift` and `Assets.xcassets/AccentColor` |
| Products | `TinderLikeClothing/Resources/catalog.json` (see the format below) |
| Where products come from | Implement `ProductRepository` (`Data/ProductRepository.swift`) to call your backend |
| How payments are taken | Implement `PaymentService` (`Data/PaymentService.swift`) |

Each product in `catalog.json` looks like this. Prices are in cents to avoid rounding errors, so `89999` is R899.99:

```json
{
  "id": "m-slim-chinos",
  "name": "Slim Stretch Chinos",
  "brand": "Northline",
  "priceCents": 89999,
  "department": "men",
  "category": "trousers",
  "sizes": ["28", "30", "32", "34", "36", "38"],
  "colorName": "Sand",
  "colorHex": "C2A878",
  "details": "Slim-fit chinos with a touch of stretch for all-day comfort.",
  "imageURLs": ["https://…/1.jpg", "https://…/2.jpg"]
}
```

`department` is `men`, `women` or `unisex`; `category` is `tops`, `trousers`, `dresses`, `outerwear`, `shoes` or `accessories`. Products with no `imageURLs` get a drawn illustration in their colour (the optional `artworkSymbol` field picks an SF Symbol).

## Project layout

```
TinderLikeClothing/
  App/         App entry point, tab bar, StoreConfig
  Models/      Product, filters, swipe deck, bag, checkout, orders (plain value types)
  Data/        ShopStore (app state), catalogue, payments, on-device persistence
  Features/    Discover (swipe deck), Product, Wishlist, Bag, Checkout, Orders
  Common/      Theme, buttons, product images & artwork
  Resources/   catalog.json
TinderLikeClothingTests/   Swift Testing unit tests
```

## Before going live

- **Real catalogue.** Point `ProductRepository` at your store's backend (Shopify Storefront API, WooCommerce, or your own API) and use your own product photography.
- **Real payments.** Use a payment provider such as Stripe (PaymentSheet supports cards and Apple Pay) with a small server that creates each payment. Card details should never touch this app or your database.
- **Order handling.** Send orders to your backend for fulfilment and confirmation emails; today they're only stored on the device.
- **Accounts (optional).** Sign in with Apple lets a shopper's wishlist and orders follow them across devices.
- **Branding.** Replace the placeholder name, icon and bundle ID. Don't use "Tinder" in your App Store listing; it's a registered trademark.

## Credits

- Started from [alejandro-piguave/TinderCloneSwiftUI](https://github.com/alejandro-piguave/TinderCloneSwiftUI) (MIT). The swipe card mechanics are adapted from that project; its dating, chat and Firebase features were removed. The original history is preserved in this repository.
- Demo product photos are loaded from the free [DummyJSON](https://dummyjson.com) demo CDN and are for demonstration only. Replace them with your own before release.
