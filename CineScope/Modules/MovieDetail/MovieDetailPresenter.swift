import Combine
import Foundation

@MainActor
final class MovieDetailPresenter: ObservableObject, MovieDetailPresenterProtocol, MovieDetailInteractorOutputProtocol {
    @Published private(set) var detailState: MovieDetailViewState = .loading
    @Published private(set) var reviewsState: ReviewsSectionState = .loading
    @Published private(set) var reviews: [Review] = []
    @Published private(set) var isLoadingMoreReviews: Bool = false
    @Published private(set) var reviewsAppendError: AppError?

    private let movieId: Int
    private let interactor: MovieDetailInteractorInputProtocol
    private let router: MovieDetailRouterProtocol

    private var hasLoaded = false
    private var currentReviewPage = 0
    private var totalReviewPages = 1
    private var seenReviewIds = Set<String>()
    private var canLoadMoreReviews: Bool { currentReviewPage < totalReviewPages }

    init(
        movieId: Int,
        interactor: MovieDetailInteractorInputProtocol,
        router: MovieDetailRouterProtocol
    ) {
        self.movieId = movieId
        self.interactor = interactor
        self.router = router
    }

    func viewDidLoad() {
        guard !hasLoaded else { return }
        hasLoaded = true
        loadDetail()
        loadFirstReviewsPage()
    }

    func retryDetail() {
        loadDetail()
        if case .error = reviewsState {
            loadFirstReviewsPage()
        }
    }

    func retryReviews() {
        loadFirstReviewsPage()
    }

    func loadNextReviewsPageIfNeeded(currentReview: Review) {
        guard reviewsState == .loaded, !isLoadingMoreReviews, reviewsAppendError == nil, canLoadMoreReviews else {
            return
        }
        let thresholdIndex = max(reviews.count - 2, 0)
        guard let index = reviews.firstIndex(where: { $0.id == currentReview.id }), index >= thresholdIndex else {
            return
        }
        loadNextReviewsPage()
    }

    func retryLoadMoreReviews() {
        guard !isLoadingMoreReviews, canLoadMoreReviews else { return }
        loadNextReviewsPage()
    }

    private func loadDetail() {
        detailState = .loading
        interactor.fetchDetailAndTrailer(movieId: movieId)
    }

    private func loadFirstReviewsPage() {
        currentReviewPage = 0
        totalReviewPages = 1
        reviews = []
        seenReviewIds.removeAll()
        isLoadingMoreReviews = false
        reviewsAppendError = nil
        reviewsState = .loading
        interactor.fetchReviews(movieId: movieId, page: 1)
    }

    private func loadNextReviewsPage() {
        isLoadingMoreReviews = true
        reviewsAppendError = nil
        interactor.fetchReviews(movieId: movieId, page: currentReviewPage + 1)
    }

    // MARK: - MovieDetailInteractorOutputProtocol

    func didFetchDetail(_ detail: MovieDetail, trailer: MovieVideo?) {
        detailState = .loaded(detail: detail, trailer: trailer)
    }

    func didFailToFetchDetail(_ error: AppError) {
        detailState = .error(error)
    }

    func didFetchReviews(page: ReviewPage) {
        isLoadingMoreReviews = false
        reviewsAppendError = nil

        if page.page == 1 {
            reviews = []
            seenReviewIds.removeAll()
        }

        let uniqueNew = page.reviews.filter { seenReviewIds.insert($0.id).inserted }
        reviews.append(contentsOf: uniqueNew)
        currentReviewPage = page.page
        totalReviewPages = page.reviews.isEmpty ? page.page : max(page.totalPages, 1)

        reviewsState = reviews.isEmpty ? .empty : .loaded
    }

    func didFailToFetchReviews(error: AppError, forPage page: Int) {
        isLoadingMoreReviews = false
        if page == 1 && reviews.isEmpty {
            reviewsState = .error(error)
        } else {
            reviewsAppendError = error
        }
    }
}
