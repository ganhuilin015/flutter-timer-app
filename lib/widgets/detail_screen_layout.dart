import 'package:flutter/material.dart';

class DetailScreenLayout extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget header;
  final Widget centerContent;
  final Widget bottomContent;
  final Color panelColor;
  final double heightFactor;
  final Alignment centerAlignment;

  const DetailScreenLayout({
    super.key,
    this.appBar,
    required this.header,
    required this.centerContent,
    required this.bottomContent,
    required this.panelColor,
    this.heightFactor = 0.82,
    this.centerAlignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: const Alignment(0, -0.12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  width: double.infinity,
                  height: constraints.maxHeight * heightFactor,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      header,
                      Expanded(
                        child: Align(
                          alignment: centerAlignment,
                          child: centerContent,
                        ),
                      ),
                      bottomContent,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
