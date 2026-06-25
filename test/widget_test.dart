import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:peblo_story/main.dart';
import 'package:peblo_story/providers/story_provider.dart';

void main() {
  testWidgets('StoryScreen Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => StoryProvider(),
        child: const StoryBuddyApp(),
      ),
    );

    // Verify the app starts and displays the header title
    expect(find.text('AI Story Buddy'), findsOneWidget);

    // Verify that the 'Read Me a Story' button is present
    expect(find.text('Read Me a Story'), findsOneWidget);
  });
}
