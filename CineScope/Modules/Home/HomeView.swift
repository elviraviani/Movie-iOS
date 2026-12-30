import SwiftUI

struct HomeView: View {
    @ObservedObject var presenter: HomePresenter

    var body: some View {
        ZStack {
            CineScopeTheme.background.ignoresSafeArea()

            switch presenter.state {
            case .loading:
                LoadingStateView()
            case .error(let error):
                ErrorStateView(error: error) {
                    presenter.viewDidLoad()
                }
            case .loaded(let genres, let movies):
                HomeContent(
                    genres: genres,
                    movies: movies,
                    onSearch: presenter.openSearch,
                    onGenres: presenter.openAllGenres,
                    onGenreSelected: presenter.didSelectGenre,
                    onMovieSelected: presenter.didSelectMovie
                )
            }
        }
        .onAppear {
            presenter.viewDidLoad()
        }
    }
}

private struct HomeContent: View {
    let genres: [Genre]
    let movies: [Movie]
    let onSearch: () -> Void
    let onGenres: () -> Void
    let onGenreSelected: (Genre) -> Void
    let onMovieSelected: (Movie) -> Void

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HomeHeader(onSearch: onSearch)

                    if let featuredMovie = movies.first {
                        HomeHero(movie: featuredMovie, onWatch: {
                            onMovieSelected(featuredMovie)
                        })
                    }

                    HomeSectionHeader(title: "Trending now", actionTitle: "See all", action: onGenres)
                    MoviePosterRow(movies: movies, onSelect: onMovieSelected)

                    HomeSectionHeader(title: "Browse by genre", actionTitle: "See all", action: onGenres)
                    GenreArtworkGrid(genres: Array(genres.prefix(8)), onSelect: onGenreSelected)
                }
                .frame(width: proxy.size.width, alignment: .leading)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
        }
    }
}

private struct HomeHeader: View {
    let onSearch: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("MOVIE")
                    .font(.title2.weight(.black))
                    .foregroundStyle(CineScopeTheme.primary)
                Text("Find your next story")
                    .font(.caption)
                    .foregroundStyle(CineScopeTheme.textSecondary)
            }

            Spacer()

            Button(action: onSearch) {
                Image(systemName: "magnifyingglass")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(CineScopeTheme.textPrimary)
                    .frame(width: 42, height: 42)
                    .background(CineScopeTheme.surfaceVariant)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Search movies")
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
    }
}

private struct HomeHero: View {
    let movie: Movie
    let onWatch: () -> Void

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: movie.backdropURL ?? movie.posterURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    CineScopeTheme.surfaceVariant
                }
            }
            .frame(height: 300)
            .frame(maxWidth: .infinity)
            .clipped()

            LinearGradient(
                colors: [.clear, CineScopeTheme.background.opacity(0.25), CineScopeTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 10) {
                Text("FEATURED MOVIE")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(CineScopeTheme.primary)

                Text(movie.title)
                    .font(.largeTitle.weight(.black))
                    .foregroundStyle(CineScopeTheme.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Label(movie.releaseYear, systemImage: "calendar")
                    Label(String(format: "%.1f", movie.voteAverage), systemImage: "star.fill")
                        .foregroundStyle(CineScopeTheme.secondary)
                }
                .font(.caption)
                .foregroundStyle(CineScopeTheme.textSecondary)

                Button(action: onWatch) {
                    Label("View details", systemImage: "play.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 11)
                        .background(CineScopeTheme.primary)
                        .clipShape(Capsule())
                }
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 16)
    }
}

private struct HomeSectionHeader: View {
    let title: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(CineScopeTheme.textPrimary)
            Spacer()
            Button(actionTitle, action: action)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(CineScopeTheme.primary)
        }
        .padding(.horizontal, 16)
    }
}

private struct MoviePosterRow: View {
    let movies: [Movie]
    let onSelect: (Movie) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 12) {
                ForEach(movies) { movie in
                    Button {
                        onSelect(movie)
                    } label: {
                        MoviePosterTile(movie: movie)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollIndicators(.hidden)
    }
}

private struct MoviePosterTile: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: movie.posterURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    ZStack {
                        CineScopeTheme.surfaceVariant
                        Image(systemName: "film")
                            .foregroundStyle(CineScopeTheme.textSecondary)
                    }
                }
            }
            .frame(width: 128, height: 188)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 14))

            Text(movie.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(CineScopeTheme.textPrimary)
                .lineLimit(2)
                .frame(width: 128, alignment: .leading)
        }
    }
}

private struct GenreArtworkGrid: View {
    let genres: [Genre]
    let onSelect: (Genre) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(genres) { genre in
                Button {
                    onSelect(genre)
                } label: {
                    GenreArtworkCard(genre: genre)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
    }
}

private struct GenreArtworkCard: View {
    let genre: Genre

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 18)
                .fill(genre.gradient)

            Image(systemName: genre.symbolName)
                .font(.system(size: 46, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(14)

            Text(genre.name)
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .padding(14)
        }
        .frame(height: 112)
    }
}

private extension Genre {
    var symbolName: String {
        switch id {
        case 28: return "bolt.fill"
        case 12: return "map.fill"
        case 16: return "sparkles"
        case 35: return "face.smiling.fill"
        case 80: return "exclamationmark.shield.fill"
        case 99: return "doc.text.image"
        case 18: return "theatermasks.fill"
        case 10751: return "figure.2.and.child.holdinghands"
        case 14: return "wand.and.stars"
        case 36: return "building.columns.fill"
        case 27: return "eye.trianglebadge.exclamationmark"
        case 10402: return "music.note"
        case 9648: return "magnifyingglass"
        case 10749: return "heart.fill"
        case 878: return "atom"
        case 10770: return "tv.fill"
        case 53: return "eye.slash.fill"
        case 10752: return "flag.fill"
        case 37: return "sunset.fill"
        default: return "film.fill"
        }
    }

    var gradient: LinearGradient {
        let colors = CineScopeTheme.genreGradients[id % CineScopeTheme.genreGradients.count]
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
