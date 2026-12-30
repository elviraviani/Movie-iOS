import SwiftUI

struct MovieDetailView: View {
    @ObservedObject var presenter: MovieDetailPresenter
    let initialTitle: String

    var body: some View {
        ZStack {
            CineScopeTheme.background.ignoresSafeArea()

            switch presenter.detailState {
            case .loading:
                LoadingStateView()
            case .error(let error):
                ErrorStateView(error: error) {
                    presenter.retryDetail()
                }
            case .loaded(let detail, let trailer):
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        MovieHeaderSection(detail: detail)

                        TrailerSection(trailer: trailer)
                            .padding(.horizontal, 16)
                            .padding(.top, 20)

                        OverviewSection(overview: detail.overview)
                            .padding(.horizontal, 16)
                            .padding(.top, 20)

                        Divider()
                            .overlay(CineScopeTheme.outline.opacity(0.55))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 20)

                        ReviewsSection(presenter: presenter)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 32)
                    }
                }
            }
        }
        .navigationTitle(currentTitle)
        .onAppear {
            presenter.viewDidLoad()
        }
        .modifier(CineScopeBackButtonModifier())
    }

    private var currentTitle: String {
        if case .loaded(let detail, _) = presenter.detailState {
            return detail.title
        }
        return initialTitle
    }
}

private struct MovieHeaderSection: View {
    let detail: MovieDetail

    private var formattedVotes: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        let count = formatter.string(from: NSNumber(value: detail.voteCount)) ?? "\(detail.voteCount)"
        return "\(count) votes"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottom) {
                AsyncImage(url: detail.backdropURL ?? detail.posterURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    default:
                        CineScopeTheme.surfaceVariant
                    }
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(16 / 9, contentMode: .fit)
                .clipped()

                LinearGradient(
                    colors: [.clear, CineScopeTheme.background.opacity(0.85), CineScopeTheme.background],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }

            HStack(alignment: .top, spacing: 14) {
                AsyncImage(url: detail.posterURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    default:
                        CineScopeTheme.surfaceVariant
                    }
                }
                .frame(width: 104, height: 156)
                .background(CineScopeTheme.surfaceVariant)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 6) {
                    Text(detail.title)
                        .font(.title3.weight(.bold))
                        .foregroundColor(CineScopeTheme.textPrimary)

                    if let tagline = detail.tagline {
                        Text(tagline)
                            .font(.caption)
                            .italic()
                            .foregroundColor(CineScopeTheme.textSecondary)
                    }

                    HStack(spacing: 8) {
                        if detail.voteAverage > 0 {
                            RatingBadge(rating: detail.voteAverage)
                        }
                        Text(formattedVotes)
                            .font(.caption)
                            .foregroundColor(CineScopeTheme.textSecondary)
                    }
                    .padding(.top, 2)

                    if !detail.metadataLine.isEmpty {
                        Text(detail.metadataLine)
                            .font(.caption)
                            .foregroundColor(CineScopeTheme.textSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.top, -36)

            if !detail.genres.isEmpty {
                GenreChipFlowLayout(spacing: 8) {
                    ForEach(detail.genres) { genre in
                        Text(genre.name)
                            .font(.caption.weight(.medium))
                            .foregroundColor(CineScopeTheme.textPrimary)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(CineScopeTheme.surfaceVariant)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
}

private struct TrailerSection: View {
    let trailer: MovieVideo?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Official Trailer")
                .font(.headline)
                .foregroundColor(CineScopeTheme.textPrimary)

            if let trailer {
                YouTubePlayerSection(video: trailer)
            } else {
                TrailerUnavailableView()
            }
        }
    }
}

private struct OverviewSection: View {
    let overview: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Overview")
                .font(.headline)
                .foregroundColor(CineScopeTheme.textPrimary)

            Text(overview.isEmpty ? "No synopsis available." : overview)
                .font(.subheadline)
                .foregroundColor(CineScopeTheme.textSecondary)
                .lineSpacing(3)
        }
    }
}

private struct ReviewsSection: View {
    @ObservedObject var presenter: MovieDetailPresenter

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "text.bubble")
                    .foregroundColor(CineScopeTheme.primary)
                Text("User Reviews")
                    .font(.headline)
                    .foregroundColor(CineScopeTheme.textPrimary)
            }

            switch presenter.reviewsState {
            case .loading:
                PaginationLoadingFooter()
            case .error(let error):
                PaginationErrorFooter(error: error) {
                    presenter.retryReviews()
                }
            case .empty:
                Text("No user reviews yet for this movie.")
                    .font(.subheadline)
                    .foregroundColor(CineScopeTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(CineScopeTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            case .loaded:
                ForEach(presenter.reviews) { review in
                    ReviewCardView(review: review)
                        .onAppear {
                            presenter.loadNextReviewsPageIfNeeded(currentReview: review)
                        }
                }

                if presenter.isLoadingMoreReviews {
                    PaginationLoadingFooter()
                } else if let appendError = presenter.reviewsAppendError {
                    PaginationErrorFooter(error: appendError) {
                        presenter.retryLoadMoreReviews()
                    }
                }
            }
        }
    }
}

private struct ReviewCardView: View {
    let review: Review
    @State private var isExpanded = false

    private var isLong: Bool { review.content.count > 220 }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                AsyncImage(url: review.avatarURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    default:
                        Image(systemName: "person.fill")
                            .font(.system(size: 16))
                            .foregroundColor(CineScopeTheme.textSecondary)
                    }
                }
                .frame(width: 40, height: 40)
                .background(CineScopeTheme.surfaceVariant)
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(review.author)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(CineScopeTheme.textPrimary)
                        .lineLimit(1)

                    Text(subtitleLine)
                        .font(.caption2)
                        .foregroundColor(CineScopeTheme.textSecondary)
                        .lineLimit(1)
                }

                Spacer()

                if let rating = review.rating {
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(CineScopeTheme.secondary)
                        Text(String(format: "%.1f", rating))
                            .font(.caption.weight(.bold))
                            .foregroundColor(CineScopeTheme.textPrimary)
                    }
                }
            }

            Text(review.content)
                .font(.subheadline)
                .foregroundColor(CineScopeTheme.textPrimary.opacity(0.9))
                .lineLimit(isExpanded ? nil : 4)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                }

            if isLong {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                } label: {
                    Text(isExpanded ? "Show less" : "Read more")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(CineScopeTheme.primary)
                }
            }
        }
        .padding(14)
        .background(CineScopeTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var subtitleLine: String {
        ["@\(review.username)", review.formattedDate]
            .filter { !$0.isEmpty }
            .joined(separator: " • ")
    }
}

private struct GenreChipFlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX, currentX > bounds.minX {
                currentX = bounds.minX
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: ProposedViewSize(size))
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
