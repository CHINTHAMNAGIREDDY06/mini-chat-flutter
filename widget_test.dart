import 'package:flutter_test/flutter_test.dart';
import 'package:mini_chat/main.dart';

void main() {
  testWidgets('Mini Chat displays the five sample messages', (tester) async {
    await tester.pumpWidget(const MiniChatApp());

    expect(find.text('Mini Chat'), findsOneWidget);
    expect(find.text('Good morning!'), findsOneWidget);
    expect(find.text('How are you?'), findsOneWidget);
    expect(find.text('I am fine, thank you.'), findsOneWidget);
    expect(find.text('Are you coming to the meeting?'), findsOneWidget);
    expect(find.text('Yes, I will be there at 10.'), findsOneWidget);
  });
}
