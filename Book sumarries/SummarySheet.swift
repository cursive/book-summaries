//
//  SummarySheet.swift
//  Book sumarries
//
//  Created by Verk on 8/9/25.
//

import SwiftUI
import SwiftData

struct SummarySheet: View {
    let book: Book
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [AppSettings]
    
    @State private var isGeneratingSummary = false
    @State private var summaryError: String?
    @State private var currentSummaryText = ""
    @StateObject private var geminiService = GeminiService()
    
    private var appSettings: AppSettings {
        settings.first ?? AppSettings()
    }
    
    private var bookSummaries: [Summary] {
        book.summaries.sorted(by: { (summary1: Summary, summary2: Summary) in
            summary1.dateCreated > summary2.dateCreated
        })
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Generate summary section
                VStack(spacing: 16) {
                    Button(action: generateSummary) {
                        HStack {
                            if isGeneratingSummary {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Generating Summary...")
                            } else {
                                Image(systemName: "brain.head.profile")
                                Text("Summarize to Now")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(isGeneratingSummary || book.readingProgress == 0.0 || appSettings.geminiApiKey == nil)
                    
                    if let error = summaryError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                    }
                    
                    if appSettings.geminiApiKey == nil {
                        Text("Please add your Gemini API key in Settings")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
                .background(Color(UIColor.systemGroupedBackground))
                
                // Previous summaries
                if bookSummaries.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        
                        Text("No Summaries Yet")
                            .font(.title2)
                            .fontWeight(.medium)
                        
                        Text("Generate your first summary to see it here")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(bookSummaries, id: \.id) { summary in
                            SummaryRowView(summary: summary)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Book Summary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func generateSummary() {
        guard let apiKey = appSettings.geminiApiKey else {
            summaryError = "Please add your Gemini API key in Settings"
            return
        }
        
        isGeneratingSummary = true
        summaryError = nil
        
        Task {
            do {
                // Create a prompt for the current reading progress
                let progressPercentage = Int(book.readingProgress * 100)
                let prompt = """
                Please provide a concise summary of the book "\(book.title)" by \(book.author ?? "Unknown Author") up to \(progressPercentage)% of the book.
                
                Focus on:
                - Main plot points and character development so far
                - Key themes and ideas introduced
                - Important events that have occurred
                - Character relationships and conflicts
                
                Keep the summary engaging but concise (2-3 paragraphs maximum).
                """
                
                let summaryText = try await geminiService.generateSummary(prompt: prompt, apiKey: apiKey)
                
                await MainActor.run {
                    // Create and save the summary
                    let newSummary = Summary(
                        bookId: book.id,
                        content: summaryText,
                        progressAtSummary: book.readingProgress,
                        chapterRange: "Up to \(progressPercentage)%"
                    )
                    
                    book.summaries.append(newSummary)
                    modelContext.insert(newSummary)
                    
                    try? modelContext.save()
                    
                    isGeneratingSummary = false
                }
                
            } catch {
                await MainActor.run {
                    summaryError = "Failed to generate summary: \(error.localizedDescription)"
                    isGeneratingSummary = false
                }
            }
        }
    }
}

struct SummaryRowView: View {
    let summary: Summary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(summary.chapterRange ?? "Summary")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(Int(summary.progressAtSummary * 100))%")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.2))
                    .cornerRadius(8)
            }
            
            Text(summary.content)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(nil)
            
            HStack {
                Text(summary.dateCreated, format: .dateTime.day().month().year().hour().minute())
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    let book = Book(
        id: "sample",
        title: "Sample Book",
        author: "Test Author",
        filePath: "/sample/path"
    )
    book.readingProgress = 0.5
    
    return SummarySheet(book: book)
        .modelContainer(for: [Book.self, Summary.self, AppSettings.self], inMemory: true)
} 