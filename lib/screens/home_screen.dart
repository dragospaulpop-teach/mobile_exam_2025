import 'package:flutter/material.dart';

import 'detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final movies = [
      {
        'title': 'Flutter: The Movie',
        'genre': 'Sci-Fi',
        'description':
            'In a world where apps crash daily, one framework rises above the rest to bring smooth 60fps experiences to all platforms.',
      },
      {
        'title': 'The Amazing Adventures of a Flutter Developer',
        'genre': 'Adventure',
        'description':
            'Follow a junior developer on an epic journey through widget trees, state management, and endless hot reloads.',
      },
      {
        'title': 'Dart Wars',
        'genre': 'Action',
        'description':
            'Two rival teams battle it out: Team Native vs Team Cross-Platform. Only one can survive the app store reviews.',
      },
      {
        'title': 'Widget World',
        'genre': 'Animation',
        'description':
            'A heartwarming tale about a tiny StatelessWidget who dreams of becoming a StatefulWidget one day.',
      },
      {
        'title': 'The Null Safety Chronicles',
        'genre': 'Horror',
        'description':
            'When null values haunt a production app, a brave team of developers must migrate to null safety before it is too late.',
      },
    ];

    return Scaffold(
      // BUG 1
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'My Movies',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),

          // BUG 2
          ListView.builder(
            itemCount: movies.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(movies[index]['title']!),
                subtitle: Text(movies[index]['genre']!),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // BUG 3
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      // BUG 4
                      builder: (context) => DetailScreen(movie: movies[0]),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
