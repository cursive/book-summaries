import Foundation
import SwiftData
// Readium imports temporarily disabled due to API compatibility
// import ReadiumShared
// import ReadiumStreamer

// MARK: - Book Model
@Model
final class Book {
    var id: String
    var title: String
    var author: String?
    var filePath: String
    var coverImageData: Data?
    var lastReadPosition: String? // Readium locator JSON
    var tableOfContents: Data? // Cached TOC data
    var readingProgress: Double // 0.0 to 1.0
    var dateAdded: Date
    var lastReadDate: Date?
    var fileSize: Int64
    var summaries: [Summary] = []
    
    init(id: String, title: String, author: String? = nil, filePath: String, fileSize: Int64 = 0) {
        self.id = id
        self.title = title
        self.author = author
        self.filePath = filePath
        self.fileSize = fileSize
        self.readingProgress = 0.0
        self.dateAdded = Date()
    }
}

// MARK: - Summary Model
@Model
final class Summary {
    var id: String
    var bookId: String
    var content: String
    var progressAtSummary: Double
    var chapterRange: String?
    var dateCreated: Date
    
    init(bookId: String, content: String, progressAtSummary: Double, chapterRange: String? = nil) {
        self.id = UUID().uuidString
        self.bookId = bookId
        self.content = content
        self.progressAtSummary = progressAtSummary
        self.chapterRange = chapterRange
        self.dateCreated = Date()
    }
}

// MARK: - App Settings Model
@Model
final class AppSettings {
    var selectedFolderPath: String?
    var lastScanDate: Date?
    var geminiApiKey: String?
    var readingTheme: String
    var fontSize: Double
    var lineHeight: Double
    var margins: Double
    
    init() {
        self.selectedFolderPath = nil
        self.lastScanDate = nil
        self.geminiApiKey = nil
        self.readingTheme = "light" // Default theme
        self.fontSize = 16.0
        self.lineHeight = 1.5
        self.margins = 20.0
    }
} 