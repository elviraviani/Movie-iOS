import Foundation

enum MovieDetailViewState: Equatable {
    case loading
    case loaded(detail: MovieDetail, trailer: MovieVideo?)
    case error(AppError)
}

enum ReviewsSectionState: Equatable {
    case loading
    case loaded
    case empty
    case error(AppError)
}

@MainActor
protocol MovieDetailPresenterProtocol: AnyObject {
    var detailState: MovieDetailViewState { get }
    var reviewsState: ReviewsSectionState { get }
    var reviews: [Review] { get }
    var isLoadingMoreReviews: Bool { get }
    var reviewsAppendError: AppError? { get }
    func viewDidLoad()
    func retryDetail()
    func retryReviews()
    func loadNextReviewsPageIfNeeded(currentReview: Review)
    func retryLoadMoreReviews()
}

protocol MovieDetailInteractorInputProtocol: AnyObject {
    func fetchDetailAndTrailer(movieId: Int)
    func fetchReviews(movieId: Int, page: Int)
}

@MainActor
protocol MovieDetailInteractorOutputProtocol: AnyObject {
    func didFetchDetail(_ detail: MovieDetail, trailer: MovieVideo?)
    func didFailToFetchDetail(_ error: AppError)
    func didFetchReviews(page: ReviewPage)
    func didFailToFetchReviews(error: AppError, forPage page: Int)
}

@MainActor
protocol MovieDetailRouterProtocol: AnyObject {
    func navigateBack()
}
