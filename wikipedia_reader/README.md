# Wikipedia Reader

A Flutter app that displays random Wikipedia articles using the [Wikipedia REST API](https://www.mediawiki.org/wiki/API:Rest_API_reference).

## Features

- **Random articles** — Fetch and display random Wikipedia article summaries
- **Article details** — Title, description, thumbnail image, and extract
- **Error handling** — Shows user-friendly messages when loading fails
- **MVVM architecture** — Clean separation between View, ViewModel, and Model

## Requirements

- Flutter SDK ^3.11.1
- Dart ^3.11.1

## Getting Started

### Prerequisites

- [Flutter](https://flutter.dev/docs/get-started/install) installed and configured

### Installation

1. Clone the repository and navigate to the project:

   ```bash
   cd wikipedia_reader
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app:

   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart    # App entry, views (ArticleView, ArticlePage, ArticleWidget), ViewModel, Model
└── summary.dart # Summary data models and JSON parsing
```

## Architecture

The app follows the **MVVM** pattern:

- **Model** (`ArticleModel`) — Fetches article data from the Wikipedia REST API
- **ViewModel** (`ArticleViewModel`) — Manages state (loading, summary, errors) and notifies the view
- **View** (`ArticleView`, `ArticlePage`, `ArticleWidget`) — Renders UI and reacts to ViewModel changes via `ListenableBuilder`

## Dependencies

- `flutter` — UI framework
- `http` — HTTP client for API requests
