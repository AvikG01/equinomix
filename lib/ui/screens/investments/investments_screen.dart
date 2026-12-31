import 'package:alpha/api/api_models.dart';
import 'package:alpha/extensions.dart';
import 'package:alpha/logic/accounts_logic.dart';
import 'package:alpha/logic/financial_market_logic.dart';
import 'package:alpha/logic/hints_logic.dart';
import 'package:alpha/services.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/common/alpha_alert_dialog.dart';
import 'package:alpha/ui/common/alpha_animations.dart';
import 'package:alpha/ui/common/alpha_button.dart';
import 'package:alpha/ui/common/alpha_scaffold.dart';
import 'package:alpha/ui/screens/investments/dialogs/confirm_buy_stock_dialog.dart';
import 'package:alpha/ui/screens/investments/dialogs/investments_landing_dialog.dart';
import 'package:alpha/ui/screens/investments/dialogs/stock_units_input_dialog.dart';
import 'package:alpha/ui/screens/investments/widgets/esg_label.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_listing.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_graph.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_price_change.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_risk_label.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_sector_card.dart';
import 'package:alpha/ui/screens/investments/widgets/stock_unit_controller.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

class InvestmentsScreen extends StatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  State<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen> {
  Stock _selectedStock = marketManager.stocks.first;
  final StockUnitController _controller = StockUnitController();
  InvestmentAccount get investments =>
      accountsManager.getInvestmentAccount(activePlayer);

  void _handleAdjustUnits(BuildContext context) {
    context.showDialog(buildStockUnitsInputDialog(context, _controller, () {
      context.dismissDialog();
    }));
  }

  void _handleBuyShare(BuildContext context) {
    if (_controller.units <= 0) {
      context.showSnackbar(message: "✋🏼 Please specify valid equity units");
      return;
    }

    final double totalValue = _selectedStock.price * _controller.units;

    if (investments.balance < totalValue) {
      context.showSnackbar(message: "✋🏼 Insufficient investment balance");
      return;
    }

    context.showDialog(buildConfirmBuyStockDialog(
        context, _selectedStock, _controller.units, () async {
      final response = await gameStateProvider.executeMarketTrade(MarketTradeRequest(
        symbol: _selectedStock.code,
        units: _controller.units,
        action: TradeAction.buy,
        price: _selectedStock.price,
      ));
      if (context.mounted) {
        context.dismissDialog();
        if (response.success) {
          context.showSnackbar(
              message: "📈 Trade Executed: Bought ${_controller.units}x ${_selectedStock.code}");
          setState(() {});
        } else {
          context.showSnackbar(message: "❌ ${response.message}");
        }
      }
    }));
  }

  void _handleSellShare(BuildContext context) {
    if (_controller.units <= 0) {
      context.showSnackbar(message: "✋🏼 Please specify valid equity units");
      return;
    }

    final int units = investments.getStockUnits(_selectedStock.item);

    if (units < _controller.units) {
      context.showSnackbar(message: "✋🏼 Insufficient owned shares to liquidate");
      return;
    }

    final AlphaDialogBuilder dialog = _buildConfirmSellDialog(context, () async {
      final response = await gameStateProvider.executeMarketTrade(MarketTradeRequest(
        symbol: _selectedStock.code,
        units: _controller.units,
        action: TradeAction.sell,
        price: _selectedStock.price,
      ));
      if (context.mounted) {
        context.dismissDialog();
        if (response.success) {
          context.showSnackbar(
              message: "📉 Trade Executed: Liquidated ${_controller.units}x ${_selectedStock.code}");
          setState(() {});
        } else {
          context.showSnackbar(message: "❌ ${response.message}");
        }
      }
    });

    context.showDialog(dialog);
  }

  @override
  Widget build(BuildContext context) {
    return AlphaScaffold(
      title: "Equities Terminal",
      landingDialog: (hintsManager.shouldShowHint(activePlayer, Hint.investment))
          ? AlphaDialogBuilder.dismissable(
              title: "Equities Briefing",
              dismissText: "Enter Markets",
              width: 360.0,
              child: const InvestmentsLandingDialog())
          : null,
      onTapBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        const SizedBox(height: 12.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildStockMarketColumn(),
            const SizedBox(width: 24.0),
            Builder(builder: (context) => _buildInvestmentDetailsColumn(context)),
          ],
        ),
      ],
    );
  }

  Widget _buildStockMarketColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: [
            Container(
              width: 6.0,
              height: 18.0,
              decoration: BoxDecoration(
                color: EquinomixColors.cyan,
                borderRadius: BorderRadius.circular(3.0),
              ),
            ),
            const SizedBox(width: 8.0),
            const Text(
              "GLOBAL EQUITY MARKETS",
              style: TextStyle(
                fontFamily: "LexendMega",
                fontWeight: FontWeight.w800,
                fontSize: 14.0,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
        SizedBox(
          height: 640.0,
          width: 360.0,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: marketManager.stocks
                  .map((stock) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedStock = stock),
                          child: StockListing(
                            stock: stock,
                            selected: _selectedStock == stock,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInvestmentDetailsColumn(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            _buildStockDetailsContainer(),
            const SizedBox(width: 16.0),
            _buildInvestmentAccountContainer(),
          ],
        ),
        const SizedBox(height: 18.0),
        _buildTransactionControls(context),
      ],
    );
  }

  Widget _buildStockDetailsContainer() {
    return Container(
      width: 375.0,
      height: 440.0,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: EquinomixColors.borderGlassHover, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18.0,
            offset: Offset(0, 6.0),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: AutoSizeText(
                  _selectedStock.name,
                  maxLines: 1,
                  style: const TextStyle(
                    fontFamily: "LexendMega",
                    fontWeight: FontWeight.w800,
                    fontSize: 20.0,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10.0),
              StockPriceChangeIndicator(
                change: _selectedStock.percentPriceChange(),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: <Widget>[
              StockRiskLabel(risk: _selectedStock.risk),
              const SizedBox(width: 8.0),
              if (_selectedStock.esgRating > 0)
                ESGLabel(_selectedStock.esgRating),
              const SizedBox(width: 8.0),
              StockSectorCard(_selectedStock.item.sector),
            ],
          ),
          const SizedBox(height: 18.0),
          Row(
            children: <Widget>[
              _GenericTitleValue(
                title: "Current Price",
                value: _selectedStock.price.prettyCurrency,
                width: 130.0,
              ),
              ListenableBuilder(
                listenable: investments,
                builder: (context, _) => _GenericTitleValue(
                  title: "Portfolio Stake",
                  value: (() {
                    final owned = investments.getStockUnits(_selectedStock.item);
                    return "${(owned * _selectedStock.price).prettyCurrency} ($owned)";
                  })(),
                  width: 190.0,
                ),
              ),
            ],
          ),
          const Spacer(),
          Center(
            child: LargeStockGraph(
              width: 325.0,
              height: 190.0,
              stock: _selectedStock,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestmentAccountContainer() {
    return Container(
      width: 310.0,
      height: 440.0,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceGlass,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: EquinomixColors.borderGlassHover, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18.0,
            offset: Offset(0, 6.0),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            "CASH BALANCE",
            style: TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontWeight: FontWeight.w700,
              fontSize: 11.0,
              color: EquinomixColors.textSecondary,
              letterSpacing: 1.0,
            ),
          ),
          ListenableBuilder(
            listenable: investments,
            builder: (context, child) => AnimatedNumber(
              investments.balance,
              style: const TextStyle(
                fontFamily: "JetBrains Mono",
                fontWeight: FontWeight.w800,
                fontSize: 26.0,
                color: EquinomixColors.cyan,
              ),
              formatCurrency: true,
            ),
          ),
          const SizedBox(height: 14.0),
          const Text(
            "PORTFOLIO VALUATION",
            style: TextStyle(
              fontFamily: "Plus Jakarta Sans",
              fontWeight: FontWeight.w700,
              fontSize: 11.0,
              color: EquinomixColors.textSecondary,
              letterSpacing: 1.0,
            ),
          ),
          ListenableBuilder(
            listenable: investments,
            builder: (builder, _) => AnimatedNumber(
              investments.getPortfolioValue(),
              style: const TextStyle(
                fontFamily: "JetBrains Mono",
                fontWeight: FontWeight.w800,
                fontSize: 26.0,
                color: EquinomixColors.gold,
              ),
              formatCurrency: true,
            ),
          ),
          const SizedBox(height: 4.0),
          Builder(
            builder: (context) {
              final double profitChange = investments.getPortfolioProfit();
              final double percentChange =
                  investments.getPortfolioValueChangePercent();

              final Color color = profitChange > 0
                  ? EquinomixColors.emerald
                  : (profitChange < 0 ? EquinomixColors.coral : EquinomixColors.textMuted);

              return Row(
                children: <Widget>[
                  Icon(
                    profitChange >= 0
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: color,
                    size: 16.0,
                  ),
                  const SizedBox(width: 4.0),
                  Text(
                    "${profitChange.prettyCurrency} ($percentChange%)",
                    style: TextStyle(
                      fontFamily: "JetBrains Mono",
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.0,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14.0),
          Expanded(
            child: ListenableBuilder(
              listenable: investments,
              builder: (context, _) => _PortfolioTable(investments),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionControls(BuildContext context) {
    return Container(
      width: 701.0,
      height: 185.0,
      padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 26.0),
      decoration: BoxDecoration(
        color: EquinomixColors.bgSurfaceElevated,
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                "TRANSACTION UNITS",
                style: TextStyle(
                  fontFamily: "Plus Jakarta Sans",
                  fontWeight: FontWeight.w700,
                  fontSize: 12.0,
                  color: EquinomixColors.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8.0),
              StockUnitSelector(
                controller: _controller,
                onTapEdit: () => _handleAdjustUnits(context),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              const Text(
                "TOTAL ESTIMATED VALUE",
                style: TextStyle(
                  fontFamily: "Plus Jakarta Sans",
                  fontWeight: FontWeight.w700,
                  fontSize: 12.0,
                  color: EquinomixColors.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => AnimatedNumber(
                  _selectedStock.price * _controller.units,
                  formatCurrency: true,
                  style: const TextStyle(
                    fontFamily: "JetBrains Mono",
                    fontWeight: FontWeight.w900,
                    fontSize: 32.0,
                    color: EquinomixColors.gold,
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
              Row(
                children: <Widget>[
                  AlphaButton(
                    width: 170.0,
                    height: 52.0,
                    title: "Buy Stake",
                    icon: Icons.add_shopping_cart_rounded,
                    color: EquinomixColors.emerald,
                    onTap: () => _handleBuyShare(context),
                  ),
                  const SizedBox(width: 16.0),
                  AlphaButton(
                    width: 175.0,
                    height: 52.0,
                    title: "Liquidate",
                    icon: Icons.sell_rounded,
                    color: EquinomixColors.coral,
                    onTap: () => _handleSellShare(context),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  AlphaDialogBuilder _buildConfirmSellDialog(
      BuildContext context, void Function() onTapConfirm) {
    return AlphaDialogBuilder(
      title: "Liquidate Equity Stake",
      child: Column(
        children: <Widget>[
          const Text(
            "Confirm liquidation order:",
            style: TextStyle(
              fontSize: 16.0,
              color: EquinomixColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            "${_controller.units} units of ${_selectedStock.name}",
            style: const TextStyle(
              fontFamily: "LexendMega",
              fontWeight: FontWeight.w700,
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14.0),
          Text(
            (_controller.units * _selectedStock.price).prettyCurrency,
            style: const TextStyle(
              fontFamily: "JetBrains Mono",
              color: EquinomixColors.emerald,
              fontSize: 38.0,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      cancel: DialogButtonData.cancel(context),
      next: DialogButtonData.confirm(onTap: onTapConfirm),
    );
  }
}

class _GenericTitleValue extends StatelessWidget {
  final String title;
  final String value;
  final double width;

  const _GenericTitleValue({
    required this.title,
    required this.value,
    this.width = 130.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w700,
            fontSize: 10.0,
            color: EquinomixColors.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4.0),
        SizedBox(
          width: width,
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: "JetBrains Mono",
              fontWeight: FontWeight.w800,
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
        )
      ],
    );
  }
}

class _PortfolioTable extends StatelessWidget {
  final InvestmentAccount investments;

  const _PortfolioTable(this.investments);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(
          horizontalInside: BorderSide(
            color: EquinomixColors.borderGlass.withOpacity(0.5),
            width: 1.0,
          ),
        ),
        columnWidths: const {
          0: FixedColumnWidth(55.0),
          1: FlexColumnWidth(),
          2: FixedColumnWidth(48.0),
          3: FixedColumnWidth(65.0),
        },
        children: <TableRow>[
          _buildTableHeader(),
          ...marketManager.stocks.map((stock) {
            final int units = investments.getStockUnits(stock.item);
            final double totalValue = stock.price * units;

            return _buildTableRow(
              stock.code,
              totalValue.prettyCurrency,
              units.toString(),
              investments.getStockProfitPercent(stock.item,
                  endNth: gameManager.round - 1),
            );
          })
        ],
      ),
    );
  }
}

TableRow _buildTableHeader() {
  return TableRow(
    decoration: BoxDecoration(
      color: EquinomixColors.bgDark.withOpacity(0.5),
      borderRadius: BorderRadius.circular(6.0),
    ),
    children: const <Widget>[
      Padding(
        padding: EdgeInsets.symmetric(vertical: 6.0, horizontal: 2.0),
        child: Text(
          "CODE",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w800,
            fontSize: 10.0,
            color: EquinomixColors.textSecondary,
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
        child: Text(
          "VALUE",
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w800,
            fontSize: 10.0,
            color: EquinomixColors.textSecondary,
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(vertical: 6.0, horizontal: 2.0),
        child: Text(
          "UNITS",
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w800,
            fontSize: 10.0,
            color: EquinomixColors.textSecondary,
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(vertical: 6.0, horizontal: 2.0),
        child: Text(
          "RETURN",
          style: TextStyle(
            fontFamily: "Plus Jakarta Sans",
            fontWeight: FontWeight.w800,
            fontSize: 10.0,
            color: EquinomixColors.textSecondary,
          ),
        ),
      ),
    ],
  );
}

TableRow _buildTableRow(
    String code, String value, String units, double percentChange) {
  final Color changeColor = percentChange == 0
      ? EquinomixColors.textMuted
      : (percentChange < 0 ? EquinomixColors.coral : EquinomixColors.emerald);

  return TableRow(
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 2.0),
        child: Text(
          code,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: "LexendMega",
            fontWeight: FontWeight.w700,
            fontSize: 11.0,
            color: EquinomixColors.cyan,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: AutoSizeText(
          value,
          maxLines: 1,
          style: const TextStyle(
            fontFamily: "JetBrains Mono",
            fontWeight: FontWeight.w700,
            fontSize: 12.0,
            color: Colors.white,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 2.0),
        child: Text(
          units,
          style: const TextStyle(
            fontFamily: "JetBrains Mono",
            fontWeight: FontWeight.w600,
            fontSize: 12.0,
            color: EquinomixColors.textSecondary,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 2.0),
        child: Text(
          "${percentChange > 0 ? "+" : ""}$percentChange%",
          style: TextStyle(
            fontFamily: "JetBrains Mono",
            fontWeight: FontWeight.w700,
            fontSize: 11.0,
            color: changeColor,
          ),
        ),
      ),
    ],
  );
}
