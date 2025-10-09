import SwiftUI
import FlixMediaSDK

struct ContentView: View {
    @State var configuration: WebViewConfiguration = WebViewConfiguration(
        // Insert your product parameters here. Not all of them are required.
        productParams: ProductRequestParameters(
            mpn: "product_mpn",
            ean: "product_ean",
            distId: "product_distId",
            isoCode: "product_isoCode",
            flIsoCode: "product_flIsoCode",
            brand: "product_brand",
            title: "product_title",
            price: "product_price",
            currency: "product_currency"
        ), baseURL: URL(string: "https://www.example.com")!
    )
    @State private var webViewHeight: CGFloat = 0
    
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
            
            ScrollView  {
                FlixWebView(configuration: configuration, onHeightChange: { height in
                    withAnimation {
                        webViewHeight = height
                    }
                }, onStateChange: { state in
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
                })
                .frame(height: webViewHeight)
            }
        }
    }
}

#Preview {
    ContentView()
}
