import SwiftUI

struct SearchView: View {
    @ObservedObject var presenter: SearchPresenter
    @State private var searchText = ""

    var body: some View {
        ZStack {
            MovieTheme.background.ignoresSafeArea()

            SearchResults(
                state: presenter.state,
                onSelect: presenter.didSelectMovie,
                onRetry: { presenter.search(query: searchText) }
            )
            .padding(.top, 12)
        }
        .navigationTitle("Search movies")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search for a movie"
        )
        .onSubmit(of: .search) {
            presenter.search(query: searchText)
        }
        .modifier(MovieBackButtonModifier())
    }
}

private struct SearchResults: View {
    let state: SearchViewState
    let onSelect: (Movie) -> Void
    let onRetry: () -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        Group {
            switch state {
            case .idle:
                SearchEmptyState(
                    title: "Search for a movie",
                    message: "Try a title such as Dune or The Batman.",
                    systemImage: "film"
                )
            case .loading:
                LoadingStateView()
            case .empty:
                SearchEmptyState(
                    title: "No movies found",
                    message: "Try another title.",
                    systemImage: "magnifyingglass"
                )
            case .error(let error):
                ErrorStateView(error: error, onRetry: onRetry)
            case .loaded(let movies):
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(movies) { movie in
                            Button {
                                onSelect(movie)
                            } label: {
                                SearchMovieCard(movie: movie)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct SearchEmptyState: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 34))
                .foregroundStyle(MovieTheme.primary)

            Text(title)
                .font(.headline)
                .foregroundStyle(MovieTheme.textPrimary)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(MovieTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
    }
}

private struct SearchMovieCard: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: movie.posterURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    ZStack {
                        MovieTheme.surfaceVariant
                        Image(systemName: "film")
                            .foregroundStyle(MovieTheme.textSecondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(0.68, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            Text(movie.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(MovieTheme.textPrimary)
                .lineLimit(2)

            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundStyle(MovieTheme.secondary)
                Text(String(format: "%.1f", movie.voteAverage))
                    .foregroundStyle(MovieTheme.textSecondary)
            }
            .font(.caption)
        }
    }
}
