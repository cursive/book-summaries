//
//  SettingsSheet.swift
//  Book sumarries
//
//  Created by Verk on 8/9/25.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [AppSettings]
    
    @State private var showingDocumentPicker = false
    @State private var geminiApiKey = ""
    @State private var selectedTheme = "light"
    @State private var fontSize: Double = 16.0
    @State private var lineHeight: Double = 1.4
    @State private var margins: Double = 20.0
    
    private var appSettings: AppSettings {
        if let existing = settings.first {
            return existing
        } else {
            let newSettings = AppSettings()
            modelContext.insert(newSettings)
            try? modelContext.save()
            return newSettings
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Library") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("EPUB Folder")
                            .font(.headline)
                        
                        if let folderPath = appSettings.selectedFolderPath {
                            Text(folderPath)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        } else {
                            Text("No folder selected")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Button("Select Folder") {
                            showingDocumentPicker = true
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.vertical, 4)
                    
                    if let lastScan = appSettings.lastScanDate {
                        HStack {
                            Text("Last Scan")
                            Spacer()
                            Text(lastScan, format: .dateTime.day().month().year().hour().minute())
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section("AI Summaries") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Gemini API Key")
                            .font(.headline)
                        
                        SecureField("Enter your Gemini API key", text: $geminiApiKey)
                            .textFieldStyle(.roundedBorder)
                        
                        Text("Get your free API key from Google AI Studio")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                
                Section("Reading Experience") {
                    Picker("Theme", selection: $selectedTheme) {
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                        Text("Sepia").tag("sepia")
                    }
                    .pickerStyle(.segmented)
                    
                    VStack(alignment: .leading) {
                        Text("Font Size: \(Int(fontSize))pt")
                        Slider(value: $fontSize, in: 12...24, step: 1)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Line Height: \(lineHeight, specifier: "%.1f")")
                        Slider(value: $lineHeight, in: 1.0...2.0, step: 0.1)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Margins: \(Int(margins))px")
                        Slider(value: $margins, in: 10...40, step: 5)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        saveSettings()
                        dismiss()
                    }
                }
            }
            .fileImporter(
                isPresented: $showingDocumentPicker,
                allowedContentTypes: [.folder],
                allowsMultipleSelection: false
            ) { result in
                handleFolderSelection(result)
            }
            .onAppear {
                loadCurrentSettings()
            }
        }
    }
    
    private func loadCurrentSettings() {
        geminiApiKey = appSettings.geminiApiKey ?? ""
        selectedTheme = appSettings.readingTheme
        fontSize = appSettings.fontSize
        lineHeight = appSettings.lineHeight
        margins = appSettings.margins
    }
    
    private func saveSettings() {
        appSettings.geminiApiKey = geminiApiKey.isEmpty ? nil : geminiApiKey
        appSettings.readingTheme = selectedTheme
        appSettings.fontSize = fontSize
        appSettings.lineHeight = lineHeight
        appSettings.margins = margins
        
        try? modelContext.save()
    }
    
    private func handleFolderSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            
            // Start accessing security-scoped resource
            guard url.startAccessingSecurityScopedResource() else {
                print("Failed to access security-scoped resource")
                return
            }
            
            // Store the bookmark data for persistent access
            do {
                _ = try url.bookmarkData(
                    options: .minimalBookmark,
                    includingResourceValuesForKeys: nil,
                    relativeTo: nil
                )
                
                // Store the path (bookmark data could be stored for better persistence)
                appSettings.selectedFolderPath = url.path
                
                try? modelContext.save()
            } catch {
                print("Failed to create bookmark: \(error)")
            }
            
            url.stopAccessingSecurityScopedResource()
            
        case .failure(let error):
            print("Failed to select folder: \(error)")
        }
    }
}

#Preview {
    SettingsSheet()
        .modelContainer(for: [AppSettings.self], inMemory: true)
} 