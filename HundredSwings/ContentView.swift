import SwiftUI

struct ContentView: View {
    @StateObject private var tracker = SwingTracker()
    @State private var showingAddCategory = false
    @State private var newCategoryName = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Progress Ring
                    ProgressRing(progress: tracker.progressPercentage, total: tracker.totalSwings)
                        .frame(width: 200, height: 200)
                        .padding(.top, 20)
                    
                    // Goal text
                    Text("\(tracker.totalSwings) / 100 Swings")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    if tracker.totalSwings >= 100 {
                        Text("🎉 Goal Complete!")
                            .font(.headline)
                            .foregroundColor(.green)
                    }
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // Swing Categories
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(tracker.categories) { category in
                            SwingCategoryCard(
                                category: category,
                                onAdd: { tracker.addSwing(to: category.id) },
                                onSubtract: { tracker.subtractSwing(from: category.id) }
                            )
                        }
                    }
                    .padding(.horizontal)
                    
                    // Add Custom Category Button
                    Button(action: { showingAddCategory = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Custom Category")
                        }
                        .font(.headline)
                        .foregroundColor(.green)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green.opacity(0.15))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                }
            }
            .background(Color(.systemBackground))
            .navigationTitle("100 Swings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: tracker.resetDay) {
                        Image(systemName: "arrow.counterclockwise")
                    }
                }
            }
            .alert("Add Category", isPresented: $showingAddCategory) {
                TextField("Category name", text: $newCategoryName)
                Button("Cancel", role: .cancel) { newCategoryName = "" }
                Button("Add") {
                    if !newCategoryName.isEmpty {
                        tracker.addCategory(name: newCategoryName)
                        newCategoryName = ""
                    }
                }
            } message: {
                Text("Enter a name for your custom swing category")
            }
        }
    }
}

// MARK: - Progress Ring
struct ProgressRing: View {
    let progress: Double
    let total: Int
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 20)
            
            // Progress circle
            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(
                    progress >= 1.0 ? Color.green : Color.green,
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)
            
            // Center content
            VStack(spacing: 4) {
                Text("\(Int(min(progress, 1.0) * 100))%")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Image(systemName: "figure.golf")
                    .font(.title)
                    .foregroundColor(.green)
            }
        }
    }
}

// MARK: - Swing Category Card
struct SwingCategoryCard: View {
    let category: SwingCategory
    let onAdd: () -> Void
    let onSubtract: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Text(category.icon)
                .font(.system(size: 32))
            
            Text(category.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(1)
            
            Text("\(category.count)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.green)
            
            HStack(spacing: 20) {
                Button(action: onSubtract) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title)
                        .foregroundColor(.red.opacity(0.8))
                }
                .disabled(category.count == 0)
                
                Button(action: onAdd) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

#Preview {
    ContentView()
}
