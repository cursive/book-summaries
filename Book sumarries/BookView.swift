//
//  BookView.swift
//  Book sumarries
//
//  Created by Verk on 8/9/25.
//

import SwiftUI
import SwiftData

struct BookView: View {
    let book: Book
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var settings: [AppSettings]
    
    @State private var showingSummarySheet = false
    @State private var currentProgress: Double = 0.0
    @State private var isLoading = true
    
    private var appSettings: AppSettings {
        settings.first ?? AppSettings()
    }
    
    var body: some View {
        ZStack {
            // Reading background based on theme
            backgroundColor
                .ignoresSafeArea()
            
            if isLoading {
                loadingView
            } else {
                readingView
            }
        }
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Summarize") {
                    showingSummarySheet = true
                }
                .disabled(currentProgress == 0.0)
            }
        }
        .sheet(isPresented: $showingSummarySheet) {
            SummarySheet(book: book)
        }
        .onAppear {
            loadBook()
        }
        .onDisappear {
            saveReadingPosition()
        }
    }
    
    private var backgroundColor: Color {
        switch appSettings.readingTheme {
        case "dark":
            return Color.black
        case "sepia":
            return Color(red: 0.96, green: 0.94, blue: 0.84)
        default:
            return Color.white
        }
    }
    
    private var textColor: Color {
        switch appSettings.readingTheme {
        case "dark":
            return Color.white
        case "sepia":
            return Color(red: 0.2, green: 0.15, blue: 0.1)
        default:
            return Color.black
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Loading \(book.title)...")
                .font(.title2)
                .foregroundColor(textColor)
            
            Text("Please wait while we prepare your book")
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
    
    private var readingView: some View {
        VStack {
            // Progress bar
            VStack(spacing: 8) {
                HStack {
                    Text("\(Int(currentProgress * 100))% complete")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if let lastRead = book.lastReadDate {
                        Text("Last read: \(lastRead, format: .dateTime.day().month())")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                ProgressView(value: currentProgress)
                    .progressViewStyle(LinearProgressViewStyle())
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Readium reader or placeholder
            ReadiumBookReader(
                book: book,
                onProgressUpdate: { progress in
                    withAnimation {
                        currentProgress = progress
                    }
                },
                onPositionChange: { locatorJSON in
                    book.lastReadPosition = locatorJSON
                    // Save position immediately for better UX
                    try? modelContext.save()
                }
            )
        }
    }
    
    private func loadBook() {
        // Simulate loading time
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation {
                currentProgress = book.readingProgress
                isLoading = false
            }
        }
    }
    
    private func saveReadingPosition() {
        // Update book progress
        book.readingProgress = currentProgress
        book.lastReadDate = Date()
        
        try? modelContext.save()
    }
    

}

#Preview {
    let book = Book(
        id: "sample",
        title: "Sample Book",
        author: "Test Author",
        filePath: "/sample/path"
    )
    
    return BookView(book: book)
        .modelContainer(for: [Book.self, Summary.self, AppSettings.self], inMemory: true)
} 