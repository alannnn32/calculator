import 'package:flutter/material.dart';

import '../logic/kalkulator_controller.dart';
import '../widgets/keypad.dart';
import '../widgets/layar_hasil.dart';

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({super.key});

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  final controller = KalkulatorController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: LayarHasil(
                  ekspresi: controller.ekspresi,
                  hasil: controller.selesai ? '' : controller.hasil,
                ),
              ),
              const Divider(),
              Expanded(
                flex: 5,
                child: Keypad(
                  onTekan: (k) => setState(() => controller.tekan(k)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
