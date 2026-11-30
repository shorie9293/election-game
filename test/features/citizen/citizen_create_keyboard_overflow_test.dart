import 'package:election_game/core/testing/app_keys.dart';
import 'package:election_game/features/citizen/presentation/citizen_create_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 実機想定ビューポート: 360x640dp / dpr 3.0
const double _kLogicalWidth = 360;
const double _kLogicalHeight = 640;
const double _kDpr = 3.0;

/// キーボードが占める高さ（dp）— Android の一般的なソフトキーボード相当
const double _kKeyboardHeightDp = 300;

void main() {
  group('CitizenCreateScreen キーボード表示時', () {
    Future<void> pumpRealisticViewport(
      WidgetTester tester, {
      required double keyboardHeightDp,
    }) async {
      tester.view.devicePixelRatio = _kDpr;
      tester.view.physicalSize =
          Size(_kLogicalWidth * _kDpr, _kLogicalHeight * _kDpr);
      tester.view.viewInsets =
          FakeViewPadding(bottom: keyboardHeightDp * _kDpr);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: CitizenCreateScreen()),
      );
      await tester.pump();
    }

    testWidgets('360x640dp + キーボード300dp でも overflow せず確定ボタンが可視域内にある',
        (tester) async {
      await pumpRealisticViewport(tester, keyboardHeightDp: _kKeyboardHeightDp);

      // 1. RenderFlex overflow 例外が出ないこと
      expect(tester.takeException(), isNull);

      // 2. 確定ボタンが可視域（キーボード上端より上）に完全に収まること
      final visibleBottom = _kLogicalHeight - _kKeyboardHeightDp;
      final buttonRect =
          tester.getRect(find.byKey(AppKeys.citizenCreateButton));
      expect(
        buttonRect.bottom,
        lessThanOrEqualTo(visibleBottom),
        reason: '確定ボタン下端=${buttonRect.bottom} は可視域下端=$visibleBottom を超えてはならない',
      );

      // 3. その状態で実際にタップできること（hit test が通る）
      await tester.tap(find.byKey(AppKeys.citizenCreateButton));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('キーボード非表示時は従来通り全要素が表示され、確定ボタンが可視域内にある', (tester) async {
      await pumpRealisticViewport(tester, keyboardHeightDp: 0);

      expect(tester.takeException(), isNull);
      expect(find.text('市民登録'), findsOneWidget);
      expect(find.byKey(AppKeys.citizenNameInput), findsOneWidget);
      expect(find.byKey(AppKeys.citizenJobSelector), findsOneWidget);

      final buttonRect =
          tester.getRect(find.byKey(AppKeys.citizenCreateButton));
      expect(buttonRect.bottom, lessThanOrEqualTo(_kLogicalHeight));
    });

    testWidgets('キーボード表示時でも名前入力→確定まで完了できる', (tester) async {
      String? createdName;
      tester.view.devicePixelRatio = _kDpr;
      tester.view.physicalSize =
          Size(_kLogicalWidth * _kDpr, _kLogicalHeight * _kDpr);
      tester.view.viewInsets =
          FakeViewPadding(bottom: _kKeyboardHeightDp * _kDpr);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: CitizenCreateScreen(
            onCitizenCreated: (citizen) => createdName = citizen.name,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byKey(AppKeys.citizenNameInput), '山田太郎');
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.citizenCreateButton));
      await tester.pump();

      expect(createdName, '山田太郎');
    });
  });
}
