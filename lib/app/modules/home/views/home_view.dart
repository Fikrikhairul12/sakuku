import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/home_controller.dart';

const _background = Color(0xFF11594D);
const _gold = Color(0xFFF5B53B);
const _ink = Color(0xFF142420);
const _mint = Color(0xFFD7ECE5);
const _muted = Color(0xFF659D93);

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ExcludeSemantics(child: _BackgroundShapes()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = math.min(constraints.maxWidth, 460.0);
                final scale = width / 390;
                return SingleChildScrollView(
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            28 * scale,
                            44 * scale,
                            28 * scale,
                            32 * scale,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _Brand(scale: scale),
                                  SizedBox(height: 28 * scale),
                                  const AspectRatio(
                                    aspectRatio: 334 / 285,
                                    child: FittedBox(child: _BalanceArtwork()),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 34 * scale),
                                child: _LandingActions(
                                  controller: controller,
                                  scale: scale,
                                  onStart: () => Get.toNamed(
                                    Routes.AUTH,
                                    arguments: AuthStep.register,
                                  ),
                                  onSignIn: () => Get.toNamed(Routes.AUTH),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundShapes extends StatelessWidget {
  const _BackgroundShapes();

  @override
  Widget build(BuildContext context) {
    final width = math.min(MediaQuery.sizeOf(context).width, 460.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: -width * .24,
          left: MediaQuery.sizeOf(context).width / 2 - width * .04,
          child: _circle(width * .83, const Color(0xFF176B5D)),
        ),
        Positioned(
          top: width * .54,
          right: MediaQuery.sizeOf(context).width / 2 + width * .19,
          child: _circle(width * .62, const Color(0xFF0D4A41)),
        ),
      ],
    );
  }

  Widget _circle(double diameter, Color color) => SizedBox.square(
    dimension: diameter,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 38 * scale,
        height: 38 * scale,
        decoration: BoxDecoration(
          color: _gold,
          borderRadius: BorderRadius.circular(12 * scale),
        ),
        child: Icon(
          Icons.account_balance_wallet_outlined,
          size: 21 * scale,
          color: _ink,
        ),
      ),
      SizedBox(width: 10 * scale),
      Flexible(
        child: Text(
          'SakuKu',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24 * scale,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}

class _BalanceArtwork extends StatelessWidget {
  const _BalanceArtwork();

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: 334,
        height: 285,
        child: Stack(
          children: [
            Positioned(
              left: 36,
              top: 34,
              child: Transform.rotate(
                angle: -.15,
                child: _card(width: 250, height: 157, color: _gold),
              ),
            ),
            Positioned(
              right: 14,
              top: 4,
              child: Transform.rotate(
                angle: .19,
                child: Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: _background, width: 4),
                  ),
                  child: const Text(
                    'Rp',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 10,
              top: 62,
              child: Transform.rotate(
                angle: .065,
                child: _card(
                  width: 262,
                  height: 170,
                  color: const Color(0xFFF8F5EB),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total saldo',
                          style: TextStyle(
                            color: Color(0xFF475954),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Text(
                          'Rp 4.250.000',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final height in [14.0, 24.0, 17.0, 34.0, 21.0])
                              Container(
                                width: 14,
                                height: height,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: height == 34 ? _background : _mint,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  child: Text(
                    'Target laptop 62%',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({
    required double width,
    required double height,
    required Color color,
    Widget? child,
  }) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(26),
      boxShadow: const [
        BoxShadow(
          color: Color(0x2507251F),
          blurRadius: 24,
          offset: Offset(0, 14),
        ),
      ],
    ),
    child: child,
  );
}

class _LandingActions extends StatelessWidget {
  const _LandingActions({
    required this.controller,
    required this.scale,
    required this.onStart,
    required this.onSignIn,
  });

  final HomeController controller;
  final double scale;
  final VoidCallback onStart;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18 * scale),
    );
    final buttonText = TextStyle(
      fontSize: 18 * scale,
      fontWeight: FontWeight.w800,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(() {
          final selected = controller.activePage;
          final slide = HomeController.slides[selected];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                slide.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 35 * scale,
                  height: 1.12,
                  letterSpacing: -.85 * scale,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 12 * scale),
              Text(
                slide.description,
                style: TextStyle(
                  color: _mint,
                  fontSize: 17 * scale,
                  height: 1.43,
                ),
              ),
              Row(
                children: [
                  for (
                    var index = 0;
                    index < HomeController.slides.length;
                    index++
                  )
                    Semantics(
                      selected: index == selected,
                      child: TextButton(
                        onPressed: () => controller.selectPage(index),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.only(right: 8 * scale),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: SizedBox(
                          height: 48 * scale,
                          child: Center(
                            child: Tooltip(
                              message: 'Slide ${index + 1}',
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: (index == selected ? 28 : 8) * scale,
                                height: 8 * scale,
                                decoration: BoxDecoration(
                                  color: index == selected ? _gold : _muted,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        }),
        FilledButton(
          onPressed: onStart,
          style: FilledButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: _ink,
            minimumSize: Size(0, 56 * scale),
            shape: buttonShape,
            textStyle: buttonText,
          ),
          child: const Text('Mulai Sekarang', textAlign: TextAlign.center),
        ),
        SizedBox(height: 12 * scale),
        OutlinedButton(
          onPressed: onSignIn,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: Size(0, 48 * scale),
            side: BorderSide(color: _muted, width: 2 * scale),
            shape: buttonShape,
            textStyle: buttonText,
          ),
          child: const Text(
            'Saya sudah punya akun',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
