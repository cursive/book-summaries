import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var books: [Book]
    @Query private var appSettingsQuery: [AppSettings]
    
    @StateObject private var scanner = EPUBScanner()
    @State private var showingSettings = false
    @State private var isScanning = false
    @State private var scanError: String?
    
    private var appSettings: AppSettings {
        appSettingsQuery.first ?? AppSettings()
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if books.isEmpty {
                    emptyStateView
                } else {
                    bookListView
                }
            }
            .navigationTitle("Books")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Settings") {
                        showingSettings = true
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await scanForBooks()
                        }
                    } label: {
                        if isScanning {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Text("Scan")
                        }
                    }
                    .disabled(isScanning || appSettings.selectedFolderPath == nil)
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsSheet()
            }
            .alert("Scan Error", isPresented: .constant(scanError != nil)) {
                Button("OK") {
                    scanError = nil
                }
            } message: {
                if let error = scanError {
                    Text(error)
                }
            }
        }
        .onAppear {
            initializeApp()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "books.vertical")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Books Found")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Select a folder in Settings and tap Scan to discover your EPUB books")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            if appSettings.selectedFolderPath == nil {
                Button("Open Settings") {
                    showingSettings = true
                }
                .buttonStyle(.borderedProminent)
            } else {
                Button("Scan for Books") {
                    Task {
                        await scanForBooks()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isScanning)
            }
        }
        .padding()
    }
    
    private var bookListView: some View {
        List {
            ForEach(books) { book in
                NavigationLink {
                    BookView(book: book)
                } label: {
                    BookRowView(book: book)
                }
            }
        }
    }
    
    private func initializeApp() {
        // Create app settings if none exist
        if appSettingsQuery.isEmpty {
            let settings = AppSettings()
            modelContext.insert(settings)
            try? modelContext.save()
        }
        
        // Auto-scan on launch if folder is selected and books are empty
        if books.isEmpty && appSettings.selectedFolderPath != nil {
            Task {
                await scanForBooks()
            }
        }
    }
    
    private func scanForBooks() async {
        guard let folderPath = appSettings.selectedFolderPath else { return }
        
        isScanning = true
        scanError = nil
        
        do {
            let folderURL = URL(fileURLWithPath: folderPath)
            let scannedBooks = try await scanner.scanFolder(at: folderURL, context: modelContext)
            
            await MainActor.run {
                appSettings.lastScanDate = Date()
                try? modelContext.save()
            }
            
            print("Successfully scanned \(scannedBooks.count) books")
            
        } catch {
            await MainActor.run {
                scanError = error.localizedDescription
            }
        }
        
        isScanning = false
    }
}

struct BookRowView: View {
    let book: Book
    
    var body: some View {
        HStack {
            // Cover image
            Group {
                if let coverData = book.coverImageData,
                   let uiImage = UIImage(data: coverData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Image(systemName: "book.closed")
                        .foregroundColor(.secondary)
                        .font(.title2)
                }
            }
            .frame(width: 40, height: 60)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(6)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.headline)
                    .lineLimit(2)
                
                if let author = book.author {
                    Text(author)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                // Progress bar
                if book.readingProgress > 0 {
                    HStack {
                        ProgressView(value: book.readingProgress)
                            .progressViewStyle(LinearProgressViewStyle())
                        
                        Text("\(Int(book.readingProgress * 100))%")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(width: 35)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
        .accessibilityLabel("\(book.title) by \(book.author ?? "Unknown author"). \(Int(book.readingProgress * 100)) percent read.")
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [Book.self, Summary.self, AppSettings.self], inMemory: true)
} 