import Foundation

enum TrailerSelector {
    private static let youtubeSite = "youtube"
    private static let typeTrailer = "trailer"
    private static let typeTeaser = "teaser"

    static func selectBestTrailer(from videos: [MovieVideo]) -> MovieVideo? {
        let youtubeVideos = videos.filter {
            $0.site.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == youtubeSite &&
            !$0.key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }

        return youtubeVideos.first(where: { $0.type.lowercased() == typeTrailer && $0.official })
            ?? youtubeVideos.first(where: { $0.type.lowercased() == typeTrailer })
            ?? youtubeVideos.first(where: { $0.type.lowercased() == typeTeaser && $0.official })
            ?? youtubeVideos.first(where: { $0.type.lowercased() == typeTeaser })
            ?? youtubeVideos.first
    }
}
