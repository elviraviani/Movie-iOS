"use strict";

const API_BASE = "https://api.themoviedb.org/3";
const IMAGE_BASE = "https://image.tmdb.org/t/p";
const STORAGE_KEY = "cinescope.tmdb.credentials";
const LANGUAGE = "id-ID";

const elements = {
  grid: document.querySelector("#movie-grid"),
  status: document.querySelector("#status"),
  genres: document.querySelector("#genre-list"),
  resultCount: document.querySelector("#result-count"),
  loadMore: document.querySelector("#load-more"),
  searchForm: document.querySelector("#search-form"),
  searchInput: document.querySelector("#search-input"),
  settingsButton: document.querySelector("#settings-button"),
  settingsDialog: document.querySelector("#settings-dialog"),
  settingsClose: document.querySelector("#settings-close"),
  credentialsForm: document.querySelector("#credentials-form"),
  apiKey: document.querySelector("#api-key"),
  accessToken: document.querySelector("#access-token"),
  credentialsError: document.querySelector("#credentials-error"),
  removeCredentials: document.querySelector("#remove-credentials"),
  connectButton: document.querySelector("#connect-button"),
  detailDialog: document.querySelector("#detail-dialog"),
  detailClose: document.querySelector("#detail-close"),
  detailContent: document.querySelector("#detail-content")
};

const state = {
  credentials: readCredentials(),
  genres: [],
  mode: "trending",
  genreId: "",
  query: "",
  page: 1,
  totalPages: 1,
  loading: false,
  requestId: 0
};

function readCredentials() {
  try {
    const stored = JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}");
    return {
      apiKey: typeof stored.apiKey === "string" ? stored.apiKey : "",
      accessToken: typeof stored.accessToken === "string" ? stored.accessToken : ""
    };
  } catch {
    return { apiKey: "", accessToken: "" };
  }
}

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function imageURL(path, size) {
  return path ? `${IMAGE_BASE}/${size}${path}` : "";
}

function year(date) {
  return typeof date === "string" && date.length >= 4 ? date.slice(0, 4) : "Tahun tidak diketahui";
}

function rating(value) {
  return Number.isFinite(Number(value)) ? Number(value).toFixed(1) : "–";
}

function setStatus(message, kind = "loading") {
  elements.status.replaceChildren();
  elements.status.hidden = false;
  elements.status.className = `status${kind === "error" ? " is-error" : ""}`;
  if (kind === "loading") {
    elements.status.append(element("span", "spinner"));
    elements.status.lastChild.setAttribute("aria-hidden", "true");
  }
  elements.status.append(document.createTextNode(message));
}

function clearStatus() {
  elements.status.hidden = true;
  elements.status.className = "status";
  elements.status.replaceChildren();
}

function showError(error) {
  elements.status.replaceChildren(document.createTextNode(error.message));
  const retry = element("button", "", "Coba lagi");
  retry.type = "button";
  retry.addEventListener("click", () => loadMovies(state.page, true));
  elements.status.append(retry);
  elements.status.hidden = false;
  elements.status.className = "status is-error";
}

async function api(path, params = {}) {
  if (!state.credentials.apiKey && !state.credentials.accessToken) {
    throw new Error("Hubungkan TMDB API key dulu untuk mulai menjelajah.");
  }
  const url = new URL(`${API_BASE}${path}`);
  url.searchParams.set("language", LANGUAGE);
  for (const [key, value] of Object.entries(params)) {
    if (value !== undefined && value !== null && value !== "") {
      url.searchParams.set(key, String(value));
    }
  }
  if (!state.credentials.accessToken) {
    url.searchParams.set("api_key", state.credentials.apiKey);
  }
  const headers = { Accept: "application/json" };
  if (state.credentials.accessToken) {
    headers.Authorization = `Bearer ${state.credentials.accessToken}`;
  }

  let response;
  try {
    response = await fetch(url, { headers });
  } catch {
    throw new Error("Tidak dapat menghubungi TMDB. Periksa koneksi internet lalu coba lagi.");
  }
  if (!response.ok) {
    if (response.status === 401) {
      throw new Error("TMDB menolak kredensial ini. Periksa API key atau access token di pengaturan.");
    }
    if (response.status === 429) {
      throw new Error("Terlalu banyak permintaan. Tunggu sebentar, lalu coba lagi.");
    }
    if (response.status >= 500) {
      throw new Error("TMDB sedang bermasalah. Coba lagi beberapa saat.");
    }
    let detail = "";
    try {
      const body = await response.json();
      detail = typeof body.status_message === "string" ? ` ${body.status_message}` : "";
    } catch {
      // The response may not contain JSON.
    }
    throw new Error(`Permintaan ke TMDB gagal (${response.status}).${detail}`);
  }
  return response.json();
}

function showSettings(message = "") {
  elements.credentialsError.textContent = message;
  elements.credentialsError.hidden = !message;
  elements.apiKey.value = state.credentials.apiKey;
  elements.accessToken.value = state.credentials.accessToken;
  elements.removeCredentials.hidden = !state.credentials.apiKey && !state.credentials.accessToken;
  elements.settingsDialog.showModal();
  (state.credentials.accessToken ? elements.accessToken : elements.apiKey).focus();
}

function setMode(mode, query = "") {
  state.mode = mode;
  state.query = query.trim();
  state.genreId = "";
  state.page = 1;
  state.totalPages = 1;
  elements.searchInput.value = state.query;
  for (const chip of elements.genres.querySelectorAll(".genre-chip")) {
    chip.classList.toggle("is-active", chip.dataset.genre === "");
  }
  document.querySelector("#catalog-title").textContent =
    mode === "search" ? `Hasil untuk “${state.query}”` : mode === "genre" ? "Film pilihan genre" : "Sedang ramai";
  loadMovies(1, true);
  document.querySelector("#catalog").scrollIntoView({ behavior: "smooth", block: "start" });
}

function movieEndpoint() {
  if (state.mode === "search") return ["/search/movie", { query: state.query, page: state.page, include_adult: false }];
  if (state.mode === "genre") {
    return ["/discover/movie", { with_genres: state.genreId, sort_by: "popularity.desc", page: state.page }];
  }
  return ["/trending/movie/week", { page: state.page }];
}

async function loadMovies(page = 1, replace = false) {
  if (state.loading && !replace) return;
  const requestId = ++state.requestId;
  state.loading = true;
  state.page = page;
  elements.loadMore.disabled = true;
  elements.loadMore.hidden = true;
  if (replace) {
    elements.grid.replaceChildren();
    elements.resultCount.textContent = "";
    setStatus("Memuat film...");
  }

  try {
    const [path, params] = movieEndpoint();
    const response = await api(path, params);
    if (requestId !== state.requestId) return;
    const movies = (response.results || []).filter((movie) => movie && Number.isFinite(movie.id));
    if (replace && movies.length === 0) {
      clearStatus();
      setStatus("Belum ada film yang cocok. Coba kata kunci atau genre lain.", "empty");
    } else {
      clearStatus();
    }
    for (const movie of movies) elements.grid.append(createMovieCard(movie));
    state.totalPages = Math.min(Number(response.total_pages) || 1, 500);
    state.page = Number(response.page) || page;
    elements.resultCount.textContent = response.total_results
      ? `${Number(response.total_results).toLocaleString("id-ID")} film`
      : "";
    elements.loadMore.hidden = state.page >= state.totalPages || movies.length === 0;
  } catch (error) {
    if (requestId !== state.requestId) return;
    if (replace && !state.credentials.apiKey && !state.credentials.accessToken) {
      setStatus(error.message, "error");
      const configure = element("button", "", "Atur API key");
      configure.type = "button";
      configure.addEventListener("click", () => showSettings());
      elements.status.append(configure);
    } else {
      showError(error);
    }
  } finally {
    if (requestId === state.requestId) {
      state.loading = false;
      elements.loadMore.disabled = false;
    }
  }
}

function createMovieCard(movie) {
  const button = element("button", "movie-card");
  button.type = "button";
  button.setAttribute("aria-label", `Lihat detail ${movie.title || "film"}`);
  const wrap = element("span", "poster-wrap");
  const poster = imageURL(movie.poster_path, "w342");
  if (poster) {
    const image = element("img", "poster-image");
    image.src = poster;
    image.alt = `Poster ${movie.title || "film"}`;
    image.loading = "lazy";
    image.decoding = "async";
    image.addEventListener("error", () => {
      image.replaceWith(element("span", "poster-fallback", movie.title || "Poster tidak tersedia"));
    }, { once: true });
    wrap.append(image);
  } else {
    wrap.append(element("span", "poster-fallback", movie.title || "Poster tidak tersedia"));
  }
  const badge = element("span", "poster-rating");
  badge.append(element("span", "", "★"), document.createTextNode(` ${rating(movie.vote_average)}`));
  wrap.append(badge);
  button.append(
    wrap,
    element("span", "movie-title", movie.title || "Judul tidak tersedia"),
    element("span", "movie-year", year(movie.release_date))
  );
  button.addEventListener("click", () => openMovie(movie.id));
  return button;
}

async function loadGenres() {
  try {
    const response = await api("/genre/movie/list");
    state.genres = Array.isArray(response.genres) ? response.genres : [];
    renderGenres();
  } catch (error) {
    const retry = element("button", "genre-chip", "Genre tidak tersedia · coba lagi");
    retry.type = "button";
    retry.setAttribute("aria-label", `Genre gagal dimuat: ${error.message}. Coba lagi.`);
    retry.addEventListener("click", loadGenres);
    elements.genres.append(retry);
  }
}

function renderGenres() {
  const all = elements.genres.querySelector('[data-genre=""]');
  elements.genres.replaceChildren(all);
  for (const genre of state.genres) {
    const chip = element("button", "genre-chip", genre.name);
    chip.type = "button";
    chip.dataset.genre = String(genre.id);
    chip.addEventListener("click", () => {
      state.mode = "genre";
      state.genreId = String(genre.id);
      state.query = "";
      state.page = 1;
      state.totalPages = 1;
      elements.searchInput.value = "";
      elements.genres.querySelectorAll(".genre-chip").forEach((item) => {
        item.classList.toggle("is-active", item === chip);
      });
      document.querySelector("#catalog-title").textContent = genre.name;
      loadMovies(1, true);
    });
    elements.genres.append(chip);
  }
}

function selectAllGenres() {
  state.mode = "trending";
  state.genreId = "";
  state.query = "";
  state.page = 1;
  elements.searchInput.value = "";
  elements.genres.querySelectorAll(".genre-chip").forEach((chip) => {
    chip.classList.toggle("is-active", chip.dataset.genre === "");
  });
  document.querySelector("#catalog-title").textContent = "Sedang ramai";
  loadMovies(1, true);
}

function chooseTrailer(videos = []) {
  const youtube = videos.filter((video) =>
    video.site === "YouTube" && video.key && /^[A-Za-z0-9_-]+$/.test(video.key)
  );
  return youtube.find((video) => video.type === "Trailer" && video.official) ||
    youtube.find((video) => video.type === "Trailer") ||
    youtube.find((video) => video.type === "Teaser" && video.official) ||
    youtube.find((video) => video.type === "Teaser") ||
    youtube[0] || null;
}

function createDetail(movie, trailer) {
  const wrapper = document.createDocumentFragment();
  const backdrop = element("div", "detail-backdrop");
  const backdropURL = imageURL(movie.backdrop_path, "w1280");
  if (backdropURL) backdrop.style.backgroundImage = `url("${backdropURL}")`;

  const head = element("div", "detail-head");
  const posterURL = imageURL(movie.poster_path, "w342");
  if (posterURL) {
    const poster = element("img", "detail-poster");
    poster.src = posterURL;
    poster.alt = `Poster ${movie.title || "film"}`;
    poster.loading = "lazy";
    head.append(poster);
  }
  const copy = element("div", "detail-head-copy");
  copy.append(element("h2", "", movie.title || "Judul tidak tersedia"));
  if (movie.tagline) copy.append(element("p", "detail-tagline", movie.tagline));
  const meta = element("div", "detail-meta");
  meta.append(
    element("span", "rating", `★ ${rating(movie.vote_average)} (${Number(movie.vote_count || 0).toLocaleString("id-ID")})`),
    element("span", "", year(movie.release_date)),
    element("span", "", movie.runtime ? `${movie.runtime} menit` : ""),
    element("span", "", movie.original_language ? movie.original_language.toUpperCase() : "")
  );
  for (const item of [...meta.children]) if (!item.textContent) item.remove();
  copy.append(meta);
  head.append(copy);
  backdrop.append(head);
  wrapper.append(backdrop);

  const body = element("div", "detail-body");
  body.append(element("h3", "", "Sinopsis"));
  body.append(element("p", "detail-overview", movie.overview || "Sinopsis belum tersedia."));
  const genres = element("div", "detail-genres");
  for (const genre of movie.genres || []) genres.append(element("span", "", genre.name));
  if (genres.childElementCount) body.append(genres);

  if (trailer) {
    body.append(element("h3", "", "Trailer"));
    const frame = element("iframe", "trailer-frame");
    frame.src = `https://www.youtube-nocookie.com/embed/${encodeURIComponent(trailer.key)}?rel=0`;
    frame.title = `Trailer ${movie.title || "film"}`;
    frame.loading = "lazy";
    frame.allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share";
    frame.referrerPolicy = "strict-origin-when-cross-origin";
    frame.allowFullscreen = true;
    body.append(frame);
  }

  const reviews = (movie.reviews?.results || []).filter((review) => review.content);
  if (reviews.length) {
    body.append(element("h3", "", "Ulasan penonton"));
    const list = element("div", "review-list");
    for (const review of reviews.slice(0, 5)) {
      const card = element("article", "review");
      const author = review.author_details?.name || review.author || "Anonim";
      const headRow = element("div", "review-head");
      headRow.append(element("span", "", author));
      if (Number.isFinite(review.author_details?.rating)) {
        headRow.append(element("span", "", `★ ${rating(review.author_details.rating)}`));
      }
      card.append(headRow, element("p", "", review.content));
      list.append(card);
    }
    body.append(list);
  }
  wrapper.append(body);
  return wrapper;
}

async function openMovie(movieId) {
  elements.detailContent.replaceChildren(element("p", "detail-loading", "Memuat detail film..."));
  if (!elements.detailDialog.open) elements.detailDialog.showModal();
  try {
    const movie = await api(`/movie/${encodeURIComponent(movieId)}`, {
      append_to_response: "videos,reviews"
    });
    const trailer = chooseTrailer(movie.videos?.results || []);
    elements.detailContent.replaceChildren(createDetail(movie, trailer));
  } catch (error) {
    elements.detailContent.replaceChildren(element("p", "detail-loading", error.message));
  }
}

elements.searchForm.addEventListener("submit", (event) => {
  event.preventDefault();
  const query = elements.searchInput.value.trim();
  if (query) setMode("search", query);
  else selectAllGenres();
});
elements.genres.querySelector('[data-genre=""]').addEventListener("click", selectAllGenres);
elements.loadMore.addEventListener("click", () => {
  if (state.page < state.totalPages) loadMovies(state.page + 1);
});
elements.settingsButton.addEventListener("click", () => showSettings());
elements.settingsClose.addEventListener("click", () => elements.settingsDialog.close());
elements.detailClose.addEventListener("click", () => elements.detailDialog.close());

elements.credentialsForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  const apiKey = elements.apiKey.value.trim();
  const accessToken = elements.accessToken.value.trim();
  elements.credentialsError.hidden = true;
  if (!apiKey && !accessToken) {
    elements.credentialsError.textContent = "Masukkan API Key atau Read Access Token.";
    elements.credentialsError.hidden = false;
    return;
  }
  elements.connectButton.disabled = true;
  elements.connectButton.textContent = "Memeriksa...";
  const previous = state.credentials;
  state.credentials = { apiKey: accessToken ? "" : apiKey, accessToken };
  try {
    await api("/genre/movie/list");
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state.credentials));
    elements.settingsDialog.close();
    state.genres = [];
    renderGenres();
    setMode("trending");
    loadGenres();
  } catch (error) {
    state.credentials = previous;
    elements.credentialsError.textContent = error.message;
    elements.credentialsError.hidden = false;
  } finally {
    elements.connectButton.disabled = false;
    elements.connectButton.textContent = "Simpan & hubungkan";
  }
});

elements.removeCredentials.addEventListener("click", () => {
  localStorage.removeItem(STORAGE_KEY);
  state.credentials = { apiKey: "", accessToken: "" };
  state.genres = [];
  renderGenres();
  elements.settingsDialog.close();
  setMode("trending");
});

if (state.credentials.apiKey || state.credentials.accessToken) {
  loadGenres();
} else {
  showSettings();
}
loadMovies(1, true);
