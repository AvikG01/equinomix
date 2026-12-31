import 'package:alpha/assets.dart';
import 'package:alpha/styles.dart';
import 'package:flutter/material.dart';

class DashboardActionCard extends StatefulWidget {
  final String title;
  final String description;
  final AlphaAsset? image;
  final void Function()? onTap;

  const DashboardActionCard({
    super.key,
    required this.title,
    required this.description,
    this.image,
    this.onTap,
  });

  @override
  State<DashboardActionCard> createState() => _DashboardActionCardState();
}

class _DashboardActionCardState extends State<DashboardActionCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 290.0,
            height: 350.0,
            decoration: BoxDecoration(
              color: EquinomixColors.bgSurfaceGlass,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: _hover ? EquinomixColors.cyan : EquinomixColors.borderGlassHover,
                width: _hover ? 2.0 : 1.5,
              ),
              boxShadow: [
                const BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 18.0,
                  offset: Offset(0, 6.0),
                ),
                if (_hover)
                  BoxShadow(
                    color: EquinomixColors.cyan.withOpacity(0.35),
                    blurRadius: 20.0,
                    spreadRadius: 1.0,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Image stage
                  Container(
                    height: 162.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C1626),
                      border: const Border(
                        bottom: BorderSide(
                          color: EquinomixColors.borderGlass,
                          width: 1.0,
                        ),
                      ),
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.8,
                        colors: [
                          EquinomixColors.cyan.withOpacity(0.15),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: widget.image != null
                        ? Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Image.asset(
                              widget.image!.path,
                              fit: BoxFit.contain,
                            ),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20.0, 14.0, 20.0, 14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title.toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: "LexendMega",
                              fontWeight: FontWeight.w800,
                              fontSize: 17.0,
                              letterSpacing: 1.0,
                              color: _hover ? EquinomixColors.cyan : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            widget.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: "Plus Jakarta Sans",
                              fontWeight: FontWeight.w500,
                              fontSize: 12.5,
                              color: EquinomixColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _hover
                                      ? EquinomixColors.cyan
                                      : EquinomixColors.bgDark,
                                  border: Border.all(
                                    color: EquinomixColors.borderGlass,
                                    width: 1.0,
                                  ),
                                ),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16.0,
                                  color: _hover ? Colors.black : EquinomixColors.cyan,
                                ),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
