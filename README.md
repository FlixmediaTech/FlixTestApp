# FlixTestApp

The **FlixTestApp** is a demo project that shows how to integrate and use the **FlixMedia iOS SDK** inside a SwiftUI app. It demonstrates SDK initialization, configuration, and embedding syndicated product content using `FlixWebView`.

The latest version of the SDK is always available in the **Releases** section of this repository.

---

## Requirements
- iOS 15.0 or later  
- Xcode 15+  
- Swift 5.9+  
- `FlixMediaSDK.xcframework` (download from **Releases**)

---

## Setup

### 1. Download & Add XCFramework
- Download the latest `FlixMediaSDK.xcframework` from the **Releases** section.  
- Add it to the project target.  
- In **Frameworks, Libraries, and Embedded Content**, set it to **Embed & Sign**.

---

### 2. Initialize the SDK
Initialize **once at app launch**. In SwiftUI, you can do it inside the `App` struct:

```
import SwiftUI
import FlixMediaSDK

@main
struct FlixTestApp: App {
    @State private var isInitialized = false

    var body: some Scene {
        WindowGroup {
            if isInitialized {
                ContentView()
            } else {
                ProgressView()
                    .task {
                        do {
                            try await FlixMedia.shared.initialize(
                                username: "username",
                                password: "password",
                                useSandbox: false
                            )
                            isInitialized = true
                        } catch {
                            print("Initialization failed: \(error)")
                        }
                    }
            }
        }
    }
}
```

### 3. Add configuration in ContentView for the webview

```
@State var configuration: WebViewConfiguration = WebViewConfiguration(
    productParams: ProductRequestParameters(
        mpn: "product_mpn",
        ean: "product_ean",
        distId: "product_distId",
        isoCode: "product_isoCode",
        flIsoCode: "product_flIsoCode"
        brand: "product_brand",
        title: "product_title",
        price: "product_price",
        currency: "product_currency"
        ), baseURL: URL(string: "https://www.example.com")!
)
```

### 4. Add variable for dynamic height

```
@State private var webViewHeight: CGFloat = 0
```

### 5. Add ScrollView

```
ScrollView {
    // FlixWebView will go here
}
```

### 6. Add FlixWebView inside your scrollview

```
@State private var logger = FlixWebViewLogger()

FlixWebView(
    configuration: configuration,
    logger: logger,
    onHeightChange: { height in
        withAnimation {
            webViewHeight = height
        }
    },
    onStateChange: { state in
        switch state {
        case .loading:
            print("isLoading")
        case .loaded:
            print("loaded")
        case .error(let error):
            print("error: \(error.localizedDescription)")
        @unknown default:
            fatalError()
        }
    }
)
```

### 7. Add frame height for dynamic height changes

```
.frame(height: webViewHeight)
```

### 8. Run the app

Build and run the app.
The syndicated product content should appear inside your scroll view with dynamic sizing.

## Notes
- Download the SDK from the **Releases** section.  
- Ensure credentials (`username`, `password`) are valid.  
- Product parameters (`mpn`, `ean`, etc.) must match actual content available in FlixMedia.  
- `FlixWebViewLogger` is optional and can be used to pass app/webview events (e.g. analytics events such as `cartButtonTapped`).  
- The demo uses **SwiftUI**, but the SDK can also be used with **UIKit**.  



---



# FlixMedia iOS SDK (XCFramework)

The **FlixMedia iOS SDK** embeds syndicated product content (images, videos, rich HTML) into iOS apps. It provides:
- A ready-to-use SwiftUI view (**FlixWebView**) for in-app rendering.
- A low-level method to obtain raw HTML when you prefer your own web view.

---

## Features
- Automatic HTML retrieval and rendering of product content.
- Dynamic height adjustment to match content.
- Loading state callbacks: `loading`, `loaded`, `error`.
- Optional height change notifications for seamless layouts.
- Thread-safe initialization and access (actor-based core).

---

## What’s Included
- `FlixMedia.xcframework`
- Public types:
  - `FlixMedia` (SDK entry point)
  - `FlixWebView` (SwiftUI wrapper over `WKWebView`)
  - `FlixWebViewLogger` (optional app/webview event bridge)
  - `WebViewConfiguration` (immutable configuration)
  - `ProductRequestParameters` (product identifiers & locale)
  - `WebViewState` (loading state enum)
  - `FlixMediaError` (error enum)

---

## Requirements
- iOS 15.0 or later
- Xcode 15+
- Swift 5.9+

---

## Installation (XCFramework)
1. Add `FlixMedia.xcframework` to your app target (**Embed & Sign** recommended).
2. If using Swift Package Manager with a **binary target**, point to your hosted `.xcframework.zip` and its checksum.
3. Clean build folder and rebuild the app.

> Note: The XCFramework itself does not require a provisioning profile; your **app** provides signing.

---

## Initialization
- Initialize the SDK once (typically at app start) using your Flix credentials.
- You can also add `useSandbox` flag if you want to use test environment.
- The SDK securely caches an ID token; if present and valid, re-authentication is skipped.

---

## Displaying Content
You have two integration paths:
- **FlixWebView** (recommended): A SwiftUI view that loads and renders syndicated content, manages height automatically, and surfaces loading/error states.
- **Raw HTML**: Obtain the HTML string and render it in your own `WKWebView` or custom web view when you need full control (e.g., non-SwiftUI stacks, complex containers).

### Optional Logger (`FlixWebViewLogger`)
`FlixWebView` accepts an optional `logger:` parameter. Use it to pass events between the app and web content (for example analytics events such as `cartButtonTapped`).

```swift
let logger = FlixWebViewLogger()

FlixWebView(
    configuration: config,
    logger: logger
)

Task {
    try? await logger.callLogFromApp("cartButtonTapped")
}
```

---

## Configuration Model
- **ProductRequestParameters**
  - `mpn` – Manufacturer Part Number
  - `ean` – EAN/UPC code
  - `distId` – Distributor/Retailer identifier
  - `isoCode`
  - `flIsoCode`
  - `brand`
  - `title`
  - `price`
  - `currency`
- **WebViewConfiguration**
  - `productParams` – The parameters above
  - `baseURL` – Base URL for resolving relative assets/links in HTML

---

## Loading States
- `WebViewState.loading` – Content is being prepared.
- `WebViewState.loaded` – Content is ready.
- `WebViewState.error(Error)` – A recoverable error occurred; you can present an error UI.

---

## Error Handling
`FlixMediaError` may surface in failures, including:
- `unauthorized`, `missingCredentials`, `notInitialized`
- `invalidStatusCode(Int)`, `serverError(message:)`
- Token lifecycle: `emptyToken`, `tokenNotFound`, `refreshFailed`
- Transport/format: `invalidResponse`, `malformedURL`

---

## Troubleshooting
- **No content appears**: Verify credentials, product parameters, and network access.
- **Unexpected layout**: Check container constraints and ensure the parent layout updates on height changes.
- **Errors after app relaunch**: Re-initialize before requesting content; stale tokens are handled, but the SDK must be initialized first.

---

## License
© FlixMedia. All rights reserved.
