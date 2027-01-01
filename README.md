# Movie-iOS
A native iOS movie discovery app built with SwiftUI, VIPER architecture, and TMDB API. Browse movies by genre, search films, view movie details, ratings, reviews, and trailers.

## GitHub Pages

The browser version is configured to deploy from the `main` branch with GitHub Actions once Pages is enabled:
https://elviraviani.github.io/Movie-iOS/

This is a browser version of the movie app, not the native iOS app. It can browse trending movies, filter by genre, search, and show movie details, reviews, and trailers. It uses TMDB directly from the browser: each visitor must enter their own TMDB API key (v3) or Read Access Token (v4) in **Pengaturan**. Credentials are stored in that browser's local storage and are not included in this repository. Get TMDB credentials at https://www.themoviedb.org/settings/api.

To publish the site, set **Settings → Pages → Build and deployment → Source** to **GitHub Actions**.
