//
//  EPUBScanner.swift
//  Book sumarries
//
//  Created by Verk on 8/9/25.
//

import Foundation
import SwiftData
// Readium imports temporarily disabled due to API compatibility
// import ReadiumShared
// import ReadiumStreamer

@MainActor
class EPUBScanner: ObservableObject {
    // Temporarily disabled Readium integration
    // private let streamer = Streamer()
    
    func scanFolder(at url: URL, context: ModelContext) async throws -> [Book] {
        guard url.startAccessingSecurityScopedResource() else {
            throw ScanError.accessDenied
        }
        defer { url.stopAccessingSecurityScopedResource() }
        
        var books: [Book] = []
        
        let resourceKeys: [URLResourceKey] = [
            .nameKey, .isDirectoryKey, .fileSizeKey, .contentModificationDateKey
        ]
        
        guard let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: resourceKeys,
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else {
            throw ScanError.invalidDirectory
        }
        
        while let fileURL = enumerator.nextObject() as? URL {
            guard fileURL.pathExtension.lowercased() == "epub" else { continue }
            
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: Set(resourceKeys))
                guard resourceValues.isDirectory != true else { continue }
                
                let fileSize = Int64(resourceValues.fileSize ?? 0)
                
                // Basic metadata extraction without Readium for now
                let title = fileURL.deletingPathExtension().lastPathComponent
                let bookId = UUID().uuidString
                
                // Create the Book object
                let book = Book(
                    id: bookId,
                    title: title,
                    author: nil, // Will be extracted with proper Readium integration later
                    filePath: fileURL.path,
                    fileSize: fileSize
                )
                
                // Save the book to the context
                context.insert(book)
                books.append(book)
                
                print("Successfully added EPUB: \(title)")
                
            } catch {
                print("Error processing file \(fileURL.path): \(error)")
                continue
            }
        }
        
        return books
    }
}

enum ScanError: Error, LocalizedError {
    case accessDenied
    case invalidDirectory
    case invalidEPUB
    
    var errorDescription: String? {
        switch self {
        case .accessDenied:
            return "Access denied to the selected folder"
        case .invalidDirectory:
            return "Invalid directory"
        case .invalidEPUB:
            return "Invalid EPUB file"
        }
    }
} 