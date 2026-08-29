import SwiftData
import SwiftUI

struct ExportView: View {
    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt == nil }, sort: \Catch.date)
    private var catches: [Catch]
    @AppStorage("useMetric") private var useMetric = false
    @State private var shareItems: [Any]?
    @State private var exportError: String?

    var body: some View {
        List {
            Section {
                Button {
                    exportCSV()
                } label: {
                    Label("Export as CSV", systemImage: "tablecells")
                }
                .disabled(catches.isEmpty)
                .accessibilityLabel("Export catches as CSV file")

                Button {
                    exportGPX()
                } label: {
                    Label("Export as GPX", systemImage: "mappin.and.ellipse")
                }
                .disabled(catches.isEmpty)
                .accessibilityLabel("Export catches as GPX file")
            } header: {
                Text("Export \(catches.count) Catches")
            } footer: {
                Text("CSV opens in Excel/Numbers. GPX imports into most GPS and map apps. Files include coordinates — share them carefully.")
            }

            if let exportError {
                Section {
                    Text(exportError)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }
        }
        .navigationTitle("Export")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: Binding(
            get: { shareItems.map { ShareBox(items: $0) } },
            set: { shareItems = $0?.items }
        )) { box in
            ShareSheet(items: box.items)
        }
    }

    private func exportCSV() {
        let content = ExportService.csv(for: catches, useMetric: useMetric)
        present(content: content, name: "CatchKeeper_Export.csv", type: "public.comma-separated-values-text")
    }

    private func exportGPX() {
        let content = ExportService.gpx(for: catches)
        present(content: content, name: "CatchKeeper_Export.gpx", type: "application.gpx+xml")
    }

    private func present(content: String, name: String, type: String) {
        let temporaryURL = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try content.write(to: temporaryURL, atomically: true, encoding: .utf8)
            exportError = nil
            shareItems = [temporaryURL]
        } catch {
            exportError = "Export failed: \(error.localizedDescription)"
        }
    }
}

private struct ShareBox: Identifiable {
    let id = UUID()
    let items: [Any]
}
