import 'package:flutter/material.dart';

class PurchaseButton extends StatefulWidget {
  const PurchaseButton(
      {super.key, required this.onPurchase, required this.label});

  final bool Function()? onPurchase;
  final Widget label;

  @override
  State<PurchaseButton> createState() => _PurchaseButtonState();
}

class _PurchaseButtonState extends State<PurchaseButton>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 120));
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: .95), weight: 1),
    TweenSequenceItem(tween: Tween(begin: .95, end: 1.0), weight: 1),
  ]).animate(_animation);

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: _scale,
        child: FilledButton(
          onPressed: widget.onPurchase == null
              ? null
              : () {
                  if (widget.onPurchase!() &&
                      !MediaQuery.disableAnimationsOf(context)) {
                    _animation.forward(from: 0);
                  }
                },
          child: widget.label,
        ),
      );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}
