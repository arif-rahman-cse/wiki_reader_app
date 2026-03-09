import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:wikipedia_reader/summary.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: ArticleView());
  }
}

class ArticleView extends StatelessWidget {
  ArticleView({super.key});
  // Instantiate your `ArticleViewModel` to test its HTTP requests.
  final ArticleViewModel articleViewModel = ArticleViewModel(ArticleModel());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wikipedia Flutter')),
      /*
      *
      ListenableBuilder listens to your ViewModel and automatically rebuilds its 
      children whenever notifyListeners() is called. In the MVVM pattern, 
      this is the key connection between your ViewModel and View.
      *
      */

      body: ListenableBuilder(
        listenable: articleViewModel,
        builder: (context, child) {
          return switch ((
            articleViewModel.loading,
            articleViewModel.summary,
            articleViewModel.errorMessage,
          )) {
            (true, _, _) => const Center(child: CircularProgressIndicator()), 
            (false, _, String message) => Center(child: Text(message)),
            (false, null, null) => Center(
              child: Text('An unknown error has occurred'),
            ),
            // The summary must be non-null in this switch case.
            (false, Summary summary, null) => ArticlePage(
              summary: summary,
              nextArticleCallback: articleViewModel.getRandomArticleSummary,
            ),
          };
        },
      ),
    );
  }
}

class ArticlePage extends StatelessWidget {
  const ArticlePage({
    super.key,
    required this.summary,
    required this.nextArticleCallback,
  });

  final Summary summary;
  final VoidCallback nextArticleCallback;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ArticleWidget(summary: summary),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: nextArticleCallback,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Next random article'),
          ),
        ],
      ),
    );
  }
}

class ArticleWidget extends StatelessWidget {
  const ArticleWidget({super.key, required this.summary});

  final Summary summary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        spacing: 10.0,
        children: [
          if (summary.hasImage)
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400, width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.network(summary.preferredSource!),
              ),
            ),
          Text(
            summary.titles.normalized,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: TextTheme.of(context).displaySmall,
          ),
          if (summary.description != null)
            Text(
              summary.description!,
              overflow: TextOverflow.ellipsis,
              style: TextTheme.of(context).bodySmall,
            ),
          Text(summary.extract),
        ],
      ),
    );
  }
}

/*
class _ArticlePageState extends State<ArticlePage> {
  late Future<Summary> futureSummary;

  @override
  void initState() {
    super.initState();
    futureSummary = ArticleModel().getRandomArticleSummary();
  }

  void _loadNewArticle() {
    setState(() {
      futureSummary = ArticleModel().getRandomArticleSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Summary>(
      future: futureSummary,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading article...'),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load article',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _loadNewArticle,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        final summary = snapshot.data!;
        return _SummaryContent(summary: summary, onRefresh: _loadNewArticle);
      },
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({
    required this.summary,
    required this.onRefresh,
  });

  final Summary summary;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title
          const SizedBox(height: 8),

          // Description (if available)
          if (summary.description != null && summary.description!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                summary.description!,
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: Colors.blue[900],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Thumbnail image (if available)
          if (summary.hasImage && summary.preferredSource != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                summary.preferredSource!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Article extract (main content)
          Text(
            summary.extract,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          // Link to full article
          if (summary.url != null)
            ElevatedButton.icon(
              onPressed: () {
                // Could add url_launcher later to open in browser
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('Read on Wikipedia'),
            ),

          const SizedBox(height: 16),

          // Refresh button
          ElevatedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Random Article'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

*/

class ArticleModel {
  Future<Summary> getRandomArticleSummary() async {
    final uri = Uri.https(
      'en.wikipedia.org',
      '/api/rest_v1/page/random/summary',
    );
    final response = await get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load article');
    }
    return Summary.fromJson(jsonDecode(response.body));
  }
}

// ArticaleViewModel holds three states: summary, errorMessage, and loading.
// summary: The current Wikipedia article data.
// errorMessage: Any error that occurred during the data fetching.
// loading : A flag to show progress indicator.

class ArticleViewModel extends ChangeNotifier {
  final ArticleModel model;
  Summary? summary;
  String? errorMessage;
  bool loading = false;

  ArticleViewModel(this.model) {
    getRandomArticleSummary();
  }

  Future<void> getRandomArticleSummary() async {
    // Notify listeners that the data is loading.
    loading = true;
    notifyListeners();
    try {
      summary = await model.getRandomArticleSummary();
      print('Artical loaded: ${summary!.titles.normalized}');
      errorMessage = null; // Clear any previous errors.
    } on ClientException catch (error) {
      errorMessage = error.message;
      print('Error loading article: $errorMessage');
      summary = null;
    }
    // Notify listeners that the data has finished loading.
    loading = false;
    notifyListeners();
  }
}
