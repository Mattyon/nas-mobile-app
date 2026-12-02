// The app runs edge-to-edge, so Android's navigation bar covers the bottom of every page.
// The show detail, season and episode pages once ended under it: the last lines of a long
// show could not be scrolled into view (reported 2026-12-02).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nas_app/detail.dart';
import 'package:nas_app/season.dart';

const double navBar = 48;

Widget withNavBar(Widget child) => MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
            size: Size(400, 800), padding: EdgeInsets.only(bottom: navBar)),
        child: child,
      ),
    );

/// The bottom padding of the scrollable content.
double contentGap(WidgetTester tester, Finder content) {
  final Padding p = tester.widget<Padding>(content);
  return (p.padding as EdgeInsets).bottom;
}

void main() {
  testWidgets('the show detail ends above the navigation bar', (WidgetTester tester) async {
    await tester.pumpWidget(withNavBar(
        const DetailScreen(item: <String, dynamic>{'title': 'Manifest', 'type': 'tv'})));
    await tester.pump();
    final Finder body = find.descendant(
        of: find.byType(SliverToBoxAdapter), matching: find.byType(Padding)).first;
    expect(contentGap(tester, body), 48 + navBar);
  });

  testWidgets('the episode page ends above the navigation bar', (WidgetTester tester) async {
    await tester.pumpWidget(withNavBar(const Scaffold(
        body: EpisodeDetail(episode: <String, dynamic>{'n': 1, 'overview': 'x'}, season: 1))));
    final ListView list = tester.widget<ListView>(find.byType(ListView));
    expect((list.padding! as EdgeInsets).bottom, 32 + navBar);
  });
}
