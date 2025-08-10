import Foundation
import ReadiumNavigator
import ReadiumShared
import ReadiumStreamer
import ReadiumAdapterGCDWebServer

final class ReadiumSupport {
    static let shared = ReadiumSupport()

    // Networking and hosting
    let httpClient: HTTPClient = DefaultHTTPClient()
    lazy var assetRetriever: AssetRetriever = AssetRetriever(httpClient: httpClient)
    // Use GCD-based HTTP server (adapter provided by toolkit)
    lazy var httpServer: HTTPServer = GCDHTTPServer(assetRetriever: assetRetriever)

    // Publication opener (EPUB/PDF/etc)
    lazy var publicationOpener: PublicationOpener = PublicationOpener(
        parser: DefaultPublicationParser(
            httpClient: httpClient,
            assetRetriever: assetRetriever,
            pdfFactory: DefaultPDFDocumentFactory()
        ),
        contentProtections: []
    )

    private init() {}
} 