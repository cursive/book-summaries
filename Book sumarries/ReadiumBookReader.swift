//
//  ReadiumBookReader.swift
//  Book sumarries
//
//  Created by Verk on 8/9/25.
//

import SwiftUI
import UIKit
import WebKit
import ReadiumShared
import ReadiumNavigator
import ReadiumStreamer

struct ReadiumBookReader: UIViewControllerRepresentable {
    let book: Book
    let onProgressUpdate: (Double) -> Void
    let onPositionChange: (String?) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let containerVC = UIViewController()
        containerVC.view.backgroundColor = .systemBackground

        Task { @MainActor in
            await loadPublication(into: containerVC, delegate: context.coordinator)
        }
        return containerVC
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

    @MainActor
    private func loadPublication(into container: UIViewController, delegate: Coordinator) async {
        let support = ReadiumSupport.shared

        guard let fileURL = FileURL(url: URL(fileURLWithPath: book.filePath)) else {
            showFallback(in: container, message: "Invalid file URL")
            return
        }

        // Retrieve asset and open publication
        do {
            let asset = try await support.assetRetriever.retrieve(url: fileURL).get()
            let publication = try await support.publicationOpener.open(asset: asset, allowUserInteraction: false, sender: container).get()

            // Build EPUB navigator
            let config = EPUBNavigatorViewController.Configuration()
            let navigator = try ReadiumNavigator.EPUBNavigatorViewController(
                publication: publication,
                initialLocation: book.lastReadPosition.flatMap { try? Locator(json: $0) },
                config: config,
                httpServer: support.httpServer
            )

            navigator.delegate = delegate

            container.addChild(navigator)
            navigator.view.frame = container.view.bounds
            navigator.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            container.view.addSubview(navigator.view)
            navigator.didMove(toParent: container)
        } catch {
            showFallback(in: container, message: "Failed to open: \(error.localizedDescription)")
        }
    }

    private func showFallback(in container: UIViewController, message: String) {
        let label = UILabel()
        label.text = "Reading: \(book.title)\n\n\(message)"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .label
        label.font = .systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        container.view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: container.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: container.view.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: container.view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: container.view.trailingAnchor, constant: -20)
        ])
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onProgressUpdate: onProgressUpdate, onPositionChange: onPositionChange, book: book)
    }

    final class Coordinator: NSObject, NavigatorDelegate, EPUBNavigatorDelegate {
        let onProgressUpdate: (Double) -> Void
        let onPositionChange: (String?) -> Void
        let book: Book

        init(onProgressUpdate: @escaping (Double) -> Void, onPositionChange: @escaping (String?) -> Void, book: Book) {
            self.onProgressUpdate = onProgressUpdate
            self.onPositionChange = onPositionChange
            self.book = book
        }

        func navigator(_ navigator: Navigator, locationDidChange locator: Locator) {
            // Persist locator JSON
            if let json = locator.jsonString {
                onPositionChange(json)
            }
            // Update progress using locator locations when available
            let progress = locator.locations.totalProgression ?? locator.locations.progression ?? 0
            onProgressUpdate(progress)
        }

        // Optional hooks we keep no-ops
        func navigator(_ navigator: Navigator, didJumpTo locator: Locator) {}
        func navigator(_ navigator: Navigator, presentError error: NavigatorError) {}
        func navigator(_ navigator: Navigator, presentExternalURL url: URL) {}
        func navigator(_ navigator: Navigator, shouldNavigateToNoteAt link: ReadiumShared.Link, content: String, referrer: String?) -> Bool { true }
        func navigator(_ navigator: Navigator, didFailToLoadResourceAt href: ReadiumShared.RelativeURL, withError error: ReadError) {}
        func navigator(_ navigator: VisualNavigator, presentationDidChange presentation: VisualNavigatorPresentation) {}
        func navigator(_ navigator: VisualNavigator, didTapAt point: CGPoint) {}
        func navigator(_ navigator: VisualNavigator, didPressKey event: KeyEvent) {}
        func navigator(_ navigator: VisualNavigator, didReleaseKey event: KeyEvent) {}
        func navigator(_ navigator: VisualNavigator, shouldNavigateToLink link: ReadiumShared.Link) -> Bool { true }
        // Removed optional EPUB-specific delegate methods to avoid nested type reference issues
        // func navigator(_ navigator: EPUBNavigatorViewController, viewportDidChange viewport: EPUBNavigatorViewController.Viewport?) {}
        // func navigator(_ navigator: EPUBNavigatorViewController, setupUserScripts userContentController: WKUserContentController) {}
    }
} 