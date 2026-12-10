import 'package:alpha/extensions.dart';
import 'package:alpha/logic/accounts_logic.dart';
import 'package:alpha/logic/budget_logic.dart';
import 'package:alpha/logic/loan_logic.dart';
import 'package:alpha/services.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_animations.dart';
import 'package:alpha/ui/common/alpha_button.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:alpha/ui/common/alpha_stat_card.dart';
import 'package:alpha/ui/screens/budgeting/dialogs/confirm_budget_dialog.dart';
import 'package:alpha/ui/screens/budgeting/widgets/budgeting_tile.dart';
import 'package:alpha/ui/screens/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';

class BudgetingScreen extends StatelessWidget {
  PlayerAccount get accounts => accountsManager.getPlayerAccount(activePlayer);
  PlayerDebt get debt => loanManager.getPlayerDebt(activePlayer);

  late final BudgetAllocation tempBudget;

  BudgetingScreen({super.key}) {
    try {
      tempBudget = BudgetAllocation(budgets: activePlayer.budgets.value);
    } catch (_) {
      tempBudget = BudgetAllocation(budgets: {
        Budget.dailyExpenses: 2,
        Budget.selfImprovement: 2,
        Budget.recreational: 2,
        Budget.investments: 2,
        Budget.savings: 2,
      });
    }
  }

  void _handleIncrementBudget(Budget budget) =>
      tempBudget[budget] = tempBudget[budget] + 1;

  void _handleDecrementBudget(Budget budget) =>
      tempBudget[budget] = tempBudget[budget] - 1;

  void _handleConfirmInvalidBudget(BuildContext context) {
    context.showSnackbar(
        message:
            "✋🏼 Invalid allocation. Ensure exactly 100% is allocated with required expenses.");
  }

  void _handleConfirmBudget(BuildContext context) {
    context.showDialog(buildConfirmBudgetDialog(context, () {
      budgetManager.applyBudget(activePlayer, tempBudget);
      context.navigateAndPopTo(DashboardScreen());
    }));
  }

  void _handleShowInfo(BuildContext context, Budget budget) {
    switch (budget) {
      case Budget.dailyExpenses:
        _handleInfoDailyExpenses(context);
        break;
      case Budget.selfImprovement:
        _handleInfoSelfImprovement(context);
        break;
      case Budget.recreational:
        _handleInfoRecreational(context);
        break;
      case Budget.investments:
        _handleInfoInvestments(context);
        break;
      case Budget.savings:
        _handleInfoSavings(context);
        break;
    }
  }

  void _handleInfoDailyExpenses(BuildContext context) {
    context.showSnackbar(
        message: "🍏 Daily expenses are a fundamental necessity for basic sustenance.");
  }

  void _handleInfoSelfImprovement(BuildContext context) {
    context.showSnackbar(
        message: "🧠 Investing in self-improvement advances professional Skill Level XP.");
  }

  void _handleInfoRecreational(BuildContext context) {
    context.showSnackbar(
        message: "🏞 Recreational spending elevates psychological Happiness.");
  }

  void _handleInfoInvestments(BuildContext context) {
    context.showSnackbar(
        message: "📈 Capital directly transferred to your Investment Account for equities.");
  }

  void _handleInfoSavings(BuildContext context) {
    context.showSnackbar(
        message: "💵 Retained as liquid reserves in your Savings Account at 2.5% yield.");
  }

  @override
  Widget build(BuildContext context) {
    return AlphaScaffold(
      title: "Wealth & Budget Allocation",
      next: ValueListenableBuilder(
        valueListenable: tempBudget.valid,
        builder: _buildConfirmBtn,
      ),
      children: <Widget>[
        const SizedBox(height: 16.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PlayerSavingsStatCard(accounts),
            const SizedBox(width: 16.0),
            PlayerInvestmentsStatCard(accounts),
          ],
        ),
        const SizedBox(height: 24.0),

        // Unallocated Capital Hologram
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          decoration: BoxDecoration(
            color: EquinomixColors.bgSurfaceGlass,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: EquinomixColors.cyan.withOpacity(0.3),
              width: 1.0,
            ),
          ),
          child: Column(
            children: [
              const Text(
                "TOTAL UNALLOCATED CAPITAL",
                style: TextStyle(
                  fontFamily: "Plus Jakarta Sans",
                  fontWeight: FontWeight.w700,
                  fontSize: 12.0,
                  color: EquinomixColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4.0),
              AnimatedNumber<double>(
                accountsManager.getUnbudgetedSavings(activePlayer),
                style: const TextStyle(
                  fontFamily: "JetBrains Mono",
                  fontSize: 38.0,
                  color: EquinomixColors.cyan,
                  fontWeight: FontWeight.w900,
                ),
                formatCurrency: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20.0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: tempBudget.value.keys
                  .map((Budget key) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: _buildBudgetingTile(key),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmBtn(BuildContext context, bool value, Widget? child) =>
      AlphaButton(
        width: 310.0,
        title: "Commit Allocation",
        color: EquinomixColors.cyan,
        disabled: !value,
        onTapDisabled: () => _handleConfirmInvalidBudget(context),
        onTap: () => _handleConfirmBudget(context),
      );

  Widget _buildBudgetingTile(Budget key) => ListenableBuilder(
        listenable: tempBudget,
        builder: (context, child) => BudgetingTile(
          title: key.title,
          proportion: tempBudget[key],
          amount: (tempBudget[key] / 10) *
              accountsManager.getUnbudgetedSavings(activePlayer),
          onIncrement: () => _handleIncrementBudget(key),
          onDecrement: () => _handleDecrementBudget(key),
          showInfo: () => _handleShowInfo(context, key),
        ),
      );
}
