import 'package:flutter/material.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, String> movie;

  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movie Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // BUG 7
                Text(
                  widget.movie['title']!,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    // BUG 6
                    !isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                  ),
                  // BUG 5
                  onPressed: () {
                    isFavorite = !isFavorite;
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Genre: ${widget.movie['genre']}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              widget.movie['description']!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
