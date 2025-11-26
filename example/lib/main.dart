import 'package:flutter/material.dart';
import 'package:flutter_star_plugin/flutter_star_plugin.dart';

void main() {
  runApp(const RatingDemoApp());
}

class RatingDemoApp extends StatelessWidget {
  const RatingDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: RatingDemoPage(),
    );
  }
}

class RatingDemoPage extends StatefulWidget {
  const RatingDemoPage({super.key});

  @override
  State<RatingDemoPage> createState() => _RatingDemoPageState();
}

class _RatingDemoPageState extends State<RatingDemoPage> {
  final _criteria = const [
    RatingCriterion(id: 'ui', label: '界面', initialRating: 3.0),
    RatingCriterion(id: 'perf', label: '性能', initialRating: 4.0, allowHalf: true),
    RatingCriterion(id: 'stability', label: '稳定性', initialRating: 2.0),
  ];

  final Map<String, double> _values = {
    'ui': 3.0,
    'perf': 4.0,
    'stability': 2.0,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('flutter_star_plugin 示例')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MultiRatingBar(
              criteria: _criteria,
              maxRating: 5,
              iconSize: 30,
              spacing: 8,
              activeColor: Colors.amber,
              inactiveColor: Colors.grey,
              animationDuration: const Duration(milliseconds: 220),
              animationCurve: Curves.easeOut,
              onChanged: (id, rating) {
                setState(() => _values[id] = rating);
              },
            ),
            const SizedBox(height: 16),
            Text('当前分数：$_values'),
          ],
        ),
      ),
    );
  }
}
