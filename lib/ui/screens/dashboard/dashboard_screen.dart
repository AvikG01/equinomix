import 'package:alpha/assets.dart';
import 'package:alpha/extensions.dart';
import 'package:alpha/logic/accounts_logic.dart';
import 'package:alpha/logic/loan_logic.dart';
import 'package:alpha/logic/skills_logic.dart';
import 'package:alpha/logic/stats_logic.dart';
import 'package:alpha/logic/data/world_event.dart';
import 'package:alpha/services.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_button.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:alpha/ui/common/alpha_skill_bar.dart';
import 'package:alpha/ui/common/alpha_stat_card.dart';
import 'package:alpha/ui/screens/assets/assets_screen.dart';
import 'package:alpha/ui/screens/budgeting/budgeting_screen.dart';
import 'package:alpha/ui/screens/business/business_owned_screen.dart';
import 'package:alpha/ui/screens/dashboard/dialog/budgeting_dialog.dart';
import 'package:alpha/ui/screens/dashboard/dialog/economic_cycle_info_dialog.dart';
import 'package:alpha/ui/screens/dashboard/widgets/dashboard_action_card.dart';
import 'package:alpha/ui/screens/investments/investments_screen.dart';
import 'package:alpha/ui/screens/next_turn/next_turn_screen.dart';
import 'package:alpha/ui/screens/next_turn/widgets/player_avatar.dart';
import 'package:alpha/ui/screens/world_event/world_event_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DashboardScreen extends StatelessWidget {
  final GlobalKey scaffoldKey = GlobalKey();

  PlayerAccount get accounts => accountsManager.getPlayerAccount(activePlayer);
  PlayerDebt get debt => loanManager.getPlayerDebt(activePlayer);
  PlayerSkill get skill => skillManager.getPlayerSkill(activePlayer);
  PlayerStats get stats => statsManager.getPlayerStats(activePlayer);

  DashboardScreen({super.key});

  void _handleEndTurn(BuildContext context) async {
    await gameStateProvider.advanceTurn();
    if (context.mounted) {
      context.navigateAndPopTo(const PlayersMenuScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlphaScaffold(
      title: "Executive Dashboard",
      key: scaffoldKey,
      useDefaultPadding: true,
      next: Builder(
        builder: (context) => AlphaButton(
          width: 250.0,
          title: "Complete Turn",
          color: EquinomixColors.emerald,
          icon: Icons.check_circle_outline_rounded,
          onTap: () => _handleEndTurn(context),
        ),
      ),
      children: <Widget>[
        const SizedBox(height: 12.0),
        _DashboardPlayerInfo(),
        const SizedBox(height: 24.0),

        ListenableBuilder(
          listenable: accounts.savings,
          builder: (context, child) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (accounts.savings.unbudgeted > 0.0) {
                Future.delayed(Durations.short4, () {
                  (scaffoldKey.currentState! as AlphaScaffoldState).showDialog(
                    buildBudgetingDialog(context, accounts.savings, () {
                      context.navigateTo(BudgetingScreen());
                    }),
                  );
                });
              }
            });
            return child!;
          },
          child: _DashboardPlayerStats(accounts, debt, skill, stats),
        ),

        const SizedBox(height: 32.0),
        const _DashboardActions(),
        const SizedBox(height: 30.0),

        if (worldEventManager.currentEvent != WorldEvent.none)
          Align(
            alignment: Alignment.centerLeft,
            child: _DashboardWorldEvent(worldEventManager.currentEvent),
          ),
      ],
    );
  }
}

class _DashboardPlayerInfo extends StatelessWidget {
  final PlayerSkill skill = skillManager.getPlayerSkill(activePlayer);
  final PlayerAccount accounts = accountsManager.getPlayerAccount(activePlayer);
  final PlayerDebt debt = loanManager.getPlayerDebt(activePlayer);

  void _handleShowEconomyInfo(BuildContext context) {
    context.showDialog(buildEconomicCycleInfoDialog(
      context,
      economyManager.currentCycle,
      economyManager.next,
      () => context.dismissDialog(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: EquinomixColors.borderGlassHover, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 16.0,
            offset: Offset(0, 4.0),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(3.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: EquinomixColors.cyan, width: 2.0),
              boxShadow: const [
                BoxShadow(color: Color(0x6600E5FF), blurRadius: 10.0),
              ],
            ),
            child: PlayerAvatarWidget(player: activePlayer, radius: 42.0),
          ),
          const SizedBox(width: 18.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activePlayer.name.toUpperCase(),
                style: const TextStyle(
                  fontFamily: "LexendMega",
                  fontWeight: FontWeight.w800,
                  fontSize: 18.0,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8.0),
              AlphaSkillBar(skill, width: 340.0),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => _handleShowEconomyInfo(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
                  decoration: BoxDecoration(
                    color: EquinomixColors.bgDark,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: EquinomixColors.gold.withOpacity(0.5),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8.0,
                        height: 8.0,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: EquinomixColors.gold,
                          boxShadow: [
                            BoxShadow(color: EquinomixColors.gold, blurRadius: 6.0),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        "Round ${gameManager.round}: ${economyManager.currentCycle.description}",
                        style: const TextStyle(
                          fontFamily: "Plus Jakarta Sans",
                          fontWeight: FontWeight.w700,
                          fontSize: 13.0,
                          color: EquinomixColors.gold,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16.0,
                        color: EquinomixColors.gold,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
              PlayerCareerStatCard(careerManager.getPlayerJob(activePlayer)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardPlayerStats extends StatelessWidget {
  final PlayerAccount accounts;
  final PlayerDebt debt;
  final PlayerSkill skill;
  final PlayerStats stats;

  const _DashboardPlayerStats(this.accounts, this.debt, this.skill, this.stats);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      direction: Axis.horizontal,
      spacing: 16.0,
      runSpacing: 16.0,
      children: <Widget>[
        PlayerAccountBalanceStatCard(accounts),
        PlayerDebtStatCard(debt),
        PlayerHappinessStatCard(stats),
        PlayerESGStatCard(stats),
      ],
    );
  }
}

class _DashboardWorldEvent extends StatelessWidget {
  final WorldEvent event;

  const _DashboardWorldEvent(this.event);

  void _handleWorldNewsInfo(BuildContext context) {
    context.showDialog(
      buildWorldEventDialog(context, worldEventManager.currentEvent, () {
        context.dismissDialog();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 920.0),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: EquinomixColors.coral.withOpacity(0.6),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33FF4B72),
            blurRadius: 16.0,
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EquinomixColors.coral.withOpacity(0.15),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: EquinomixColors.coral,
              size: 32.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "GLOBAL MACRO DISRUPTION",
                      style: TextStyle(
                        fontFamily: "LexendMega",
                        fontWeight: FontWeight.w800,
                        fontSize: 12.0,
                        color: EquinomixColors.coral,
                        letterSpacing: 1.2,
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => _handleWorldNewsInfo(context),
                      child: const Icon(
                        Icons.info_outline,
                        size: 20.0,
                        color: EquinomixColors.textSecondary,
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 4.0),
                Text(
                  "${event.title}: ${event.description}",
                  style: const TextStyle(
                    fontFamily: "Plus Jakarta Sans",
                    fontWeight: FontWeight.w600,
                    fontSize: 14.0,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideY(
      curve: Curves.easeOutCubic,
      duration: const Duration(milliseconds: 600),
      begin: 0.5,
      end: 0.0,
    );
  }
}

class _DashboardActions extends StatelessWidget {
  const _DashboardActions();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 20.0,
      runSpacing: 20.0,
      children: <Widget>[
        DashboardActionCard(
          title: "Estates & Assets",
          description: "Real estate properties and vehicle acquisitions.",
          image: AlphaAsset.dashboardAssets,
          onTap: () => context.navigateTo(const AssetsScreen()),
        ),
        DashboardActionCard(
          title: "Equities Terminal",
          description: "Geometric Brownian Motion equity trading & analytics.",
          image: AlphaAsset.dashboardInvestment,
          onTap: () => context.navigateTo(const InvestmentsScreen()),
        ),
        DashboardActionCard(
          title: "Venture Enterprises",
          description: "Monopoly & oligopoly corporate hubs with R&D.",
          image: AlphaAsset.dashboardBusiness,
          onTap: () => context.navigateTo(const BusinessOwnedScreen()),
        ),
      ],
    );
  }
}
