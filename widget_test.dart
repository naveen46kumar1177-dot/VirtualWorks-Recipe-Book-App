import 'package:flutter_test/flutter_test.dart';
import 'package:virtualworks_recipe_book/main.dart';

void main() {
  testWidgets('recipe book shows recipe list and navigation', (tester) async {
    await tester.pumpWidget(const RecipeBookApp());
    expect(find.text('My Recipe Book'), findsOneWidget);
    expect(find.text('Vegetable Fried Rice'), findsOneWidget);
    expect(find.text('Favourites'), findsOneWidget);
  });
}
