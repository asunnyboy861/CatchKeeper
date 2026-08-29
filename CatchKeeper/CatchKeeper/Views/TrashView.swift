import SwiftData
import SwiftUI

struct TrashView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt != nil }, sort: \Catch.deletedAt, order: .reverse)
    private var trashedItems: [Catch]

    var body: some View {
        List {
            if trashedItems.isEmpty {
                Text("Trash is empty")
                    .foregroundStyle(Theme.textTertiary)
            }
            ForEach(trashedItems) { item in
                HStack {
                    Text(item.speciesEmoji)
                    VStack(alignment: .leading) {
                        Text(item.speciesName)
                        if let deletedAt = item.deletedAt {
                            Text("Deleted \(deletedAt.formatted(.relative(presentation: .named)))")
                                .font(.caption)
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }
                    Spacer()
                    Button("Restore") {
                        item.deletedAt = nil
                        try? modelContext.save()
                        HapticManager.shared.success()
                    }
                    .buttonStyle(.bordered)
                    .font(.caption)
                    .accessibilityLabel("Restore \(item.speciesName)")
                }
            }
            .onDelete(perform: deletePermanently)
        }
        .navigationTitle("Trash")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: purgeExpired)
    }

    private func deletePermanently(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(trashedItems[index])
        }
        try? modelContext.save()
    }

    private func purgeExpired() {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
        let expired = trashedItems.filter { item in
            if let deletedAt = item.deletedAt {
                return deletedAt < cutoff
            }
            return false
        }
        for item in expired {
            modelContext.delete(item)
        }
        if !expired.isEmpty {
            try? modelContext.save()
        }
    }
}
