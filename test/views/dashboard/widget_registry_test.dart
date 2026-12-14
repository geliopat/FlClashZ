import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/views/dashboard/widget_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const status = DashboardWidget.currentOutbound;
  const announcement = DashboardWidget.announcement;
  const speed = DashboardWidget.networkSpeed;
  const profiles = DashboardWidget.profiles;

  test('keeps the saved places of the announcement', () {
    expect(
      withFixedCards(const [
        speed,
        status,
        profiles,
        announcement,
      ], announcement: true),
      const [speed, status, profiles, announcement],
    );
  });

  test('puts an unplaced announcement on top', () {
    expect(withFixedCards(const [speed, profiles], announcement: true), const [
      announcement,
      speed,
      profiles,
    ]);
  });

  test('keeps only the widgets selected by the dashboard header', () {
    const zapret = DashboardWidget.zapret;
    expect(
      withFixedCards(const [speed, profiles], announcement: false),
      const [speed, profiles],
    );
    expect(zapret.removable, isTrue);
    expect(
      withFixedCards(
        const [speed, zapret, profiles],
        announcement: false,
      ),
      contains(zapret),
    );
  });

  test('leaves the announcement out while the subscription sends none', () {
    expect(
      withFixedCards(const [speed, announcement, status], announcement: false),
      const [speed, status],
    );
  });
}