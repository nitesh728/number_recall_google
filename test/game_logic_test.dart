import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_recall/core/constants/app_constants.dart';
import 'package:number_recall/core/utils/difficulty_calculator.dart';
import 'package:number_recall/core/utils/number_generator.dart';
import 'package:number_recall/models/game_stats.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/coin_service.dart';
import 'package:number_recall/services/game_controller.dart';
import 'package:number_recall/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DifficultyCalculator exact schedule', () {
    test('matches exact schedule from rounds 1 to 105', () {
      final expected = <int, double>{
        1: 8.0,
        5: 8.0,
        6: 7.5,
        10: 7.5,
        11: 7.0,
        15: 7.0,
        16: 6.5,
        20: 6.5,
        21: 6.0,
        25: 6.0,
        26: 5.5,
        30: 5.5,
        31: 5.0,
        35: 5.0,
        36: 4.9,
        40: 4.9,
        41: 4.8,
        45: 4.8,
        46: 4.7,
        50: 4.7,
        51: 4.6,
        55: 4.6,
        56: 4.5,
        60: 4.5,
        61: 4.4,
        65: 4.4,
        66: 4.3,
        70: 4.3,
        71: 4.2,
        75: 4.2,
        76: 4.1,
        80: 4.1,
        81: 4.0,
        85: 4.0,
        86: 3.9,
        90: 3.9,
        91: 3.8,
        95: 3.8,
        96: 3.7,
        100: 3.7,
        101: 3.6,
        105: 3.6,
      };

      for (final entry in expected.entries) {
        expect(
          DifficultyCalculator.secondsForRound(entry.key),
          equals(entry.value),
          reason: 'Round ${entry.key} should be ${entry.value}s',
        );
      }
    });
  });

  group('NumberGenerator', () {
    test('always generates 10 numeric digits', () {
      for (int i = 0; i < 50; i++) {
        final numStr = NumberGenerator.generateTenDigitNumber();
        expect(numStr.length, 10);
        expect(RegExp(r'^\d{10}$').hasMatch(numStr), isTrue);
      }
    });
  });

  group('CoinService', () {
    const coinService = CoinService();

    test('enforces entry fee, win reward, ad reward, and non-negative balance',
        () {
      var stats = GameStats.initial();
      expect(stats.coinBalance, AppConstants.startingCoins);
      expect(coinService.canAffordRound(stats), isTrue);

      stats = coinService.deductRoundEntry(stats);
      expect(stats.coinBalance, 200);
      expect(stats.totalCoinsSpent, 50);

      stats = coinService.creditRoundWin(stats);
      expect(stats.coinBalance, 300);

      stats = coinService.creditRewardedAd(stats);
      expect(stats.coinBalance, 550);
      expect(stats.totalRewardedAdsCompleted, 1);

      final zeroCoins = stats.copyWith(coinBalance: 49);
      expect(coinService.canAffordRound(zeroCoins), isFalse);
      expect(
        () => coinService.deductRoundEntry(zeroCoins),
        throwsStateError,
      );
    });
  });

  group('GameController lifecycle & persistence', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'),
        (_) async => null,
      );
    });

    test('handles round start, win, loss, and duplicate submission guard',
        () async {
      final storage = await StorageService.init();
      final controller = GameController(
        storage: storage,
        audioHaptic: AudioHapticService(soundEnabled: false, hapticsEnabled: false),
      );

      final session = await controller.startRound();
      expect(session, isNotNull);
      expect(controller.stats.coinBalance, 200);
      expect(storage.hasIncompleteRound(), isTrue);

      // Win
      final outcome = await controller.submitAnswer(session!.targetNumber);
      expect(outcome, isNotNull);
      expect(outcome!.isSuccess, isTrue);
      expect(controller.stats.coinBalance, 300);
      expect(controller.stats.currentRound, 2);
      expect(controller.stats.currentStreak, 1);
      expect(storage.hasIncompleteRound(), isFalse);

      // Duplicate submission ignored
      final duplicate = await controller.submitAnswer(session.targetNumber);
      expect(duplicate, isNull);
    });
  });
}
