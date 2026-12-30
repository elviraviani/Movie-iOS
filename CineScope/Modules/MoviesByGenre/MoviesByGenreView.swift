import SwiftUI

struct MoviesByGenreView: View {
    @ObservedObject var presenter: MoviesByGenrePresenter

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            CineScopeTheme.background.ignoresSafeArea()

            switch presenter.state {
            case .loading:
                LoadingStateView()
            case .empty:
                EmptyStateView(
                    message: "No movies found for this genre.",
                    systemImage: "film"
                )
            case .error(let error):
                ErrorStateView(error: error) {
                    presenter.retry()
                }
            case .loaded:
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(presenter.movies) { movie in
                            MoviePosterCard(movie: movie) {
                                presenter.didSelectMovie(movie)
                            }
                            .onAppear {
                                presenter.loadNextPageIfNeeded(currentMovie: movie)
                            }
                        }
                    }
                    .padding(16)

                    if presenter.isLoadingMore {
                        PaginationLoadingFooter()
                            .padding(.horizontal, 16)
                    } else if let appendError = presenter.appendError {
                        PaginationErrorFooter(error: appendError) {
                            presenter.retryLoadMore()
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 20)
                    }
                }
                .refreshable {
                    presenter.refresh()
                }
            }
        }
        .onAppear {
            presenter.viewDidLoad()
        }
        .modifier(CineScopeBackButtonModifier())
    }
}

private struct MoviePosterCard: View {
    let movie: Movie
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: movie.posterURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .empty, .failure:
                            PosterPlaceholderView()
                        @unknown default:
                            PosterPlaceholderView()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .aspectRatio(2 / 3, contentMode: .fit)
                    .clipped()
                    .background(CineScopeTheme.surfaceVariant)

                    if movie.voteAverage > 0 {
                        RatingBadge(rating: movie.voteAverage)
                            .padding(8)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(movie.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(CineScopeTheme.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(movie.releaseYear)
                        .font(.caption)
                        .foregroundColor(CineScopeTheme.textSecondary)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(CineScopeTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

private struct PosterPlaceholderView: View {
    var body: some View {
        ZStack {
            CineScopeTheme.surfaceVariant
            Image(systemName: "film")
                .font(.system(size: 30))
                .foregroundColor(CineScopeTheme.textSecondary.opacity(0.45))
        }
    }
}
