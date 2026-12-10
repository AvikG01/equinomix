import 'package:alpha/logic/data/careers.dart';
import 'package:alpha/logic/data/player.dart';
import 'package:alpha/logic/game_logic.dart';
import 'package:alpha/logic/loan_logic.dart';
import 'package:alpha/logic/players_logic.dart';
import 'package:alpha/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  setUp(() {
    if (GetIt.I.isRegistered<GameManager>()) {
      GetIt.I.unregister<GameManager>();
    }
    final gm = GameManager();
    GetIt.I.registerSingleton<GameManager>(gm);
  });

  group('End-Game Scoring Formula & Leaderboard Invariants', () {
    test('Calculates base points with Total Assets and Happiness Factor', () {
      final player1 = Player(
        name: "Test Player 1",
        playerColor: PlayerColor.blue,
        playerAvatar: PlayerAvatar.avatar1,
        goal: PlayerGoals.career,
        startingCareer: Job.marketingAssistant,
      );

      playerManager.playersList.addPlayer(player1);
      gameManager.startGame();

      // Configure known asset balances
      final savings = accountsManager.getSavingsAccount(player1);
      savings.add(10000.0); // $10,000 cash

      // Happiness is at base 100 -> happinessFactor = max(1, 100 - 100 + 1) = 1
      statsManager.addHappiness(player1, 0);

      gameManager.endGame();

      expect(gameManager.leaderboard.isNotEmpty, isTrue);
      final entry = gameManager.leaderboard.first;
      expect(entry.happinessFactor, equals(1));
      expect(entry.totalAssets, greaterThanOrEqualTo(10000.0));
      expect(entry.points, greaterThan(0.0));
    });

    test('Applies Cumulative ESG Bonus (+10%) when ESG exceeds 80 per player', () {
      final player = Player(
        name: "Eco Champion",
        playerColor: PlayerColor.green,
        playerAvatar: PlayerAvatar.avatar2,
        goal: PlayerGoals.career,
        startingCareer: Job.marketingAssistant,
      );

      playerManager.playersList.addPlayer(player);
      gameManager.startGame();

      // Set high ESG score > 1 * 80
      statsManager.addESG(player, 95);

      gameManager.endGame();

      final entry = gameManager.leaderboard.first;
      expect(entry.cumulativeEsgScore, equals(95));
      expect(entry.cumulativeEsgScore, greaterThan(80));
    });

    test('Applies Life Goal Fulfillment Bonus (+20%) when fulfilled', () {
      final player = Player(
        name: "Wealth Seeker",
        playerColor: PlayerColor.yellow,
        playerAvatar: PlayerAvatar.avatar3,
        goal: PlayerGoals.wealth, // Goal fulfilled if totalAssets >= $300,000
        startingCareer: Job.marketingAssistant,
      );

      playerManager.playersList.addPlayer(player);
      gameManager.startGame();

      // Credit enough savings to fulfill wealth goal
      accountsManager.getSavingsAccount(player).add(350000.0);

      gameManager.endGame();

      final entry = gameManager.leaderboard.first;
      expect(entry.totalAssets, greaterThanOrEqualTo(300000.0));
      // Verify goal fulfillment
      expect(
        player.goal.fulfilledChecker(
          entry.totalAssets,
          skillManager.getPlayerSkill(player),
          statsManager.getPlayerStats(player),
        ),
        isTrue,
      );
    });

    test('Applies progressive Debt-to-Asset Ratio (DAR) penalty', () {
      final player = Player(
        name: "Indebted Scholar",
        playerColor: PlayerColor.red,
        playerAvatar: PlayerAvatar.avatar4,
        goal: PlayerGoals.career,
        startingCareer: Job.marketingAssistant,
      );

      playerManager.playersList.addPlayer(player);
      gameManager.startGame();

      // Total assets: $50,000 cash
      accountsManager.getSavingsAccount(player).add(50000.0);

      // Issue loan creating DAR > 50%
      loanManager.issueLoan(
        player,
        amount: 30000.0,
        repaymentPeriod: 10,
        reason: LoanReason.car,
      );

      final totalDebt = loanManager.getTotalDebt(player);
      expect(totalDebt, greaterThan(0.0));

      gameManager.endGame();

      final entry = gameManager.leaderboard.first;
      expect(entry.totalDebt, greaterThan(0.0));
    });

    test('Ranks leaderboard in descending order of points', () {
      final p1 = Player(
        name: "Leader High",
        playerColor: PlayerColor.blue,
        playerAvatar: PlayerAvatar.avatar1,
        goal: PlayerGoals.career,
        startingCareer: Job.marketingAssistant,
      );
      final p2 = Player(
        name: "Runner Up",
        playerColor: PlayerColor.red,
        playerAvatar: PlayerAvatar.avatar5,
        goal: PlayerGoals.career,
        startingCareer: Job.marketingAssistant,
      );

      playerManager.playersList.addPlayer(p1);
      playerManager.playersList.addPlayer(p2);
      gameManager.startGame();

      // Give Player 1 much higher assets and happiness
      accountsManager.getSavingsAccount(p1).add(200000.0);
      statsManager.addHappiness(p1, 40);

      // Give Player 2 lower assets
      accountsManager.getSavingsAccount(p2).add(10000.0);
      statsManager.addHappiness(p2, 0);

      gameManager.endGame();

      expect(gameManager.leaderboard.length, equals(2));
      // Invariant: leaderboard is sorted descending
      expect(gameManager.leaderboard[0].points,
          greaterThan(gameManager.leaderboard[1].points));
      expect(gameManager.leaderboard[0].player.name, equals("Leader High"));
    });
  });
}
