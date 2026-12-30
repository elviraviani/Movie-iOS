import SwiftUI

struct GenresView: View {
    @ObservedObject var presenter: GenresPresenter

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
                    message: "No genres available at the moment.",
                    systemImage: "square.grid.2x2"
                )
            case .error(let error):
                ErrorStateView(error: error) {
                    presenter.retry()
                }
            case .loaded(let genres):
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Explore official TMDB movie categories")
                            .font(.caption)
                            .foregroundColor(CineScopeTheme.textSecondary)
                            .padding(.horizontal, 16)
                            .padding(.top, 4)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(Array(genres.enumerated()), id: \.element.id) { index, genre in
                                GenreCardView(
                                    genre: genre,
                                    colors: CineScopeTheme.genreGradients[index % CineScopeTheme.genreGradients.count]
                                ) {
                                    presenter.didSelectGenre(genre)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                }
            }
        }
        .onAppear {
            presenter.viewDidLoad()
        }
        .modifier(CineScopeBackButtonModifier())
    }
}

private struct GenreCardView: View {
    let genre: Genre
    let colors: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundColor(.white.opacity(0.2))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(14)

                Text(genre.name)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(14)
            }
            .frame(height: 104)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
