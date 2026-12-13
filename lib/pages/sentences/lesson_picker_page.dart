import 'package:enfr/models/lesson.dart';
import 'package:enfr/services/lesson_search.dart';
import 'package:flutter/material.dart';

/// Lists the lessons to choose from. Pops with the tapped [Lesson].
class LessonPickerPage extends StatefulWidget {
  final List<Lesson> lessons;
  final Lesson selected;

  const LessonPickerPage({
    super.key,
    required this.lessons,
    required this.selected,
  });

  @override
  State<LessonPickerPage> createState() => _LessonPickerPageState();
}

class _LessonPickerPageState extends State<LessonPickerPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matches = searchLessons(widget.lessons, _searchController.text);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lessons'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    hintText: 'Search ${widget.lessons.length} lessons',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear search',
                            onPressed: () => setState(_searchController.clear),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25.0),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: matches.isEmpty
                    ? const Center(child: Text('No matching lessons'))
                    : ListView.builder(
                        itemCount: matches.length,
                        itemBuilder: (context, i) {
                          final lesson = matches[i];
                          return ListTile(
                            title: Text(lesson.title),
                            selected: lesson == widget.selected,
                            onTap: () => Navigator.pop(context, lesson),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
