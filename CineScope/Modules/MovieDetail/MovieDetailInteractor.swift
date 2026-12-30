import Foundation

final class MovieDetailInteractor: MovieDetailInteractorInputProtocol {
    weak var output: MovieDetailInteractorOutputProtocol?
    private let service: TmdbServiceProtocol
    private var detailTask: Task<Void, Never>?
    private var reviewsTask: Task<Void, Never>?

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    deinit {
        detailTask?.cancel()
        reviewsTask?.cancel()
    }

    func fetchDetailAndTrailer(movieId: Int) {
        detailTask?.cancel()
        detailTask = Task { [weak self, service] in
            async let detailRequest = service.fetchMovieDetail(movieId: movieId)
            async let videosRequest: [MovieVideo]? = try? service.fetchMovieVideos(movieId: movieId)

            do {
                let detail = try await detailRequest
                let videos = await videosRequest
                let trailer = videos.flatMap { TrailerSelector.selectBestTrailer(from: $0) }
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self?.output?.didFetchDetail(detail, trailer: trailer)
                }
            } catch {
                if error is CancellationError || Task.isCancelled { return }
                let mapped = ErrorMapper.map(error)
                await MainActor.run {
                    self?.output?.didFailToFetchDetail(mapped)
                }
            }
        }
    }

    func fetchReviews(movieId: Int, page: Int) {
        reviewsTask?.cancel()
        reviewsTask = Task { [weak self, service] in
            do {
                let reviewPage = try await service.fetchMovieReviews(movieId: movieId, page: page)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self?.output?.didFetchReviews(page: reviewPage)
                }
            } catch {
                if error is CancellationError || Task.isCancelled { return }
                let mapped = ErrorMapper.map(error)
                await MainActor.run {
                    self?.output?.didFailToFetchReviews(error: mapped, forPage: page)
                }
            }
        }
    }
}
