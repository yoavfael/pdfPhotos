//
//  ViewController.swift
//  PDF Photos Converter
//
//  Created by Hiren Tank on 19/02/26.
//

import UIKit
import WebKit
import GoogleMobileAds

class ViewController: UIViewController, WKScriptMessageHandler {
    private var webView: WKWebView!
    @IBOutlet weak var vwAd : UIView!
    var bannerView: BannerView!


//    override func viewDidLoad() {
//        super.viewDidLoad()
//
//        // Configure content controller and bridge name used by the web app
//        let contentController = WKUserContentController()
//        contentController.add(self, name: "iosBridge")
//
//        // Configure WKWebView with the content controller
//        let config = WKWebViewConfiguration()
//        config.userContentController = contentController
//
//        // Create and add the web view
//        webView = WKWebView(frame: view.bounds, configuration: config)
//        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
//        view.addSubview(webView)
//
//        // Setup AdMob banner in vwAd
//        let banner = BannerView(adSize: largeAnchoredAdaptiveBanner(width: vwAd.bounds.width))
//        banner.adUnitID = "ca-app-pub-2464178949346037/7731096722"
//        banner.rootViewController = self
//        banner.translatesAutoresizingMaskIntoConstraints = false
//        vwAd.addSubview(banner)
//        NSLayoutConstraint.activate([
//            banner.centerXAnchor.constraint(equalTo: vwAd.centerXAnchor),
//            banner.centerYAnchor.constraint(equalTo: vwAd.centerYAnchor)
//        ])
//        self.bannerView = banner
//        banner.load(Request())
//
//        // TODO: Load your web app URL here
//        // Example: if you have a local file or remote URL
//        let url = URL(string: "https://nairapreneurs.com/photoPDF/photosPDF.html")!
//        webView.load(URLRequest(url: url))
//    }
    


    override func viewDidLoad() {
        super.viewDidLoad()

        // WebView Setup
        let contentController = WKUserContentController()
        contentController.add(self, name: "iosBridge")

        let config = WKWebViewConfiguration()
        config.userContentController = contentController

        webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)

        // Create Banner
//        bannerView = BannerView(adSize: AdSizeBanner)
//        bannerView?.adUnitID = "ca-app-pub-2464178949346037/7731096722"
//        bannerView?.rootViewController = self
//        bannerView?.translatesAutoresizingMaskIntoConstraints = false
//        view.addSubview(bannerView ?? vwAd)
        
        
        let viewWidth = view.frame.size.width

        let adaptiveSize = largeAnchoredAdaptiveBanner(width: viewWidth)

        bannerView = BannerView(adSize: adaptiveSize)
        bannerView?.adUnitID = "ca-app-pub-2464178949346037/7731096722"
        bannerView?.rootViewController = self
        bannerView?.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bannerView!)

        // Layout Constraints
        NSLayoutConstraint.activate([
            
            // WebView constraints
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: bannerView.topAnchor),

            // Banner constraints
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        bannerView?.load(Request())

        let url = URL(string: "https://nairapreneurs.com/photoPDF/photosPDF.html")!
        webView.load(URLRequest(url: url))
    }


    // Intercept messages from the web app
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "iosBridge" else { return }

        // Expecting body: { base64Data: string, filename: string }
        guard let dict = message.body as? [String: Any],
              let base64String = dict["base64Data"] as? String,
              let filename = dict["filename"] as? String else {
            return
        }

        // Remove any data URL prefix like "data:application/pdf;base64,"
        let pureBase64: String
        if let last = base64String.components(separatedBy: ",").last {
            pureBase64 = last
        } else {
            pureBase64 = base64String
        }

        // Decode and share
        if let pdfData = Data(base64Encoded: pureBase64) {
            saveAndSharePDF(data: pdfData, filename: filename)
        } else {
            print("Failed to decode base64 PDF data")
        }
    }

    private func saveAndSharePDF(data: Data, filename: String) {
        // Ensure the filename has .pdf extension
        let finalFilename: String
        if filename.lowercased().hasSuffix(".pdf") {
            finalFilename = filename
        } else {
            finalFilename = filename + ".pdf"
        }

        // Write the data to a temporary file on the device
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(finalFilename)

        do {
            try data.write(to: tempURL)

            // Prepare the native share sheet
            let activityVC = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)

            // iPad popover presentation
            if let popover = activityVC.popoverPresentationController {
                popover.sourceView = self.view
                popover.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }

            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.present(activityVC, animated: true, completion: nil)
            }
        } catch {
            print("Failed to write PDF data: \(error.localizedDescription)")
        }
    }
}

