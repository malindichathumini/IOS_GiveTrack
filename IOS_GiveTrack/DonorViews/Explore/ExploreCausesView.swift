import SwiftUI

struct ExploreCausesView: View {
    @StateObject private var vm = ExploreViewModel()
    @State private var selectedCause: Cause? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // ── Header ──────────────────────────────────────────────
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Explore Causes")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Button {
                            // filter / sort sheet TODO
                        } label: {
                            Image(systemName: "line.3.horizontal")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(AppTheme.textPrimary)
                                .frame(width: 40, height: 40)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                    }

                    // Search bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15))
                            .foregroundColor(AppTheme.primary)
                        TextField("Search causes...", text: $vm.searchText)
                            .font(.system(size: 15))
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 46)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)

                    // Category filter tabs
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(CauseCategory.allCases, id: \.self) { cat in
                                CategoryPill(
                                    category: cat,
                                    isSelected: vm.selectedCategory == cat
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        vm.selectedCategory = cat
                                    }
                                }
                            }
                        }
                    }

                    Text("\(vm.filteredCauses.count) causes found")
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                .background(Color.white)

                // ── Cause list ──────────────────────────────────────────
                ScrollView(showsIndicators: false) {
                    if vm.isLoading && vm.allCauses.isEmpty {
                        ProgressView()
                            .padding(.top, 50)
                    } else if vm.allCauses.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "folder")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("No causes found")
                                .font(.headline)
                            Text("Check back later for new causes")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 80)
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(vm.filteredCauses) { cause in
                                NavigationLink(destination: CauseDetailView(cause: cause)) {
                                    ExploreCauseCard(cause: cause)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 100)
                    }
                }
                .background(AppTheme.background)
            }
            .background(AppTheme.background.ignoresSafeArea())
        }
        .onAppear {
            vm.startListening()
        }
        .onDisappear {
            vm.stopListening()
        }
    }
}

// MARK: - Category Pill
private struct CategoryPill: View {
    let category: CauseCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if category != .all {
                    Text(category.emoji).font(.system(size: 14))
                }
                Text(category.rawValue)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(isSelected ? AppTheme.primary : Color(.systemGray6))
            .cornerRadius(20)
        }
    }
}

// MARK: - Explore Cause Card (WITH DISTRICT BADGE)
struct ExploreCauseCard: View {
    let cause: Cause

    var progressColor: Color {
        switch cause.status {
        case .urgent: return AppTheme.urgent
        case .active: return AppTheme.primary
        default:      return Color(hex: "#F59E0B")
        }
    }
    
    // Extract district from location string
    private var districtName: String {
        let location = cause.location
        if location.contains(",") {
            return location.components(separatedBy: ",").first ?? "Sri Lanka"
        }
        return location
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Banner
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 0)
                    .fill(Color(hex: cause.bannerColor))
                    .frame(height: 100)
                    .overlay(
                        Text(cause.categoryEmoji)
                            .font(.system(size: 36))
                    )
            }

            // Info
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(cause.title)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                            .lineLimit(1)
                        
                        // DISTRICT BADGE
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 10))
                                .foregroundColor(AppTheme.primary)
                            Text(districtName)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(AppTheme.primary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(AppTheme.primaryLight)
                        .cornerRadius(10)
                    }
                    
                    Spacer()
                    StatusBadge(status: cause.status)
                }

                Text(cause.description)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)

                GTProgressBar(progress: cause.progress, color: progressColor)

                HStack {
                    Text("**$\(Int(cause.raisedAmount).formatted())** raised")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    Text(cause.progressPercent)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .padding(14)
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Status Badge (shared)
struct StatusBadge: View {
    let status: CauseStatus

    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(badgeColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(badgeColor.opacity(0.12))
            .cornerRadius(20)
    }

    private var badgeColor: Color {
        switch status {
        case .urgent:    return AppTheme.urgent
        case .active:    return AppTheme.active
        case .people:    return Color(hex: "#1565C0")
        case .planet:    return AppTheme.primary
        case .community: return Color(hex: "#6D28D9")
        case .completed: return AppTheme.textSecondary
        }
    }
}

#Preview {
    ExploreCausesView()
}
