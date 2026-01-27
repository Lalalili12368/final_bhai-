import 'package:flutter/material.dart';
import 'height_page.dart';

class WeightPage extends StatefulWidget {
  final String gender;
  const WeightPage({super.key, required this.gender});

  @override
  State<WeightPage> createState() => _WeightPageState();
}

class _WeightPageState extends State<WeightPage> {
  double weight = 55;
  bool isKg = true;

  final Color bg = const Color(0xFF1E2328);
  final Color yellow = const Color(0xFFF5C518);

  double get min => isKg ? 30 : 66;
  double get max => isKg ? 200 : 440;

  void switchUnit(bool toKg) {
    setState(() {
      if (toKg && !isKg) {
        weight = weight / 2.205;
      } else if (!toKg && isKg) {
        weight = weight * 2.205;
      }
      isKg = toKg;
      weight = weight.clamp(min, max);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              /// BACK ARROW
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              const Spacer(),

              const Text(
                "What's your weight?",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _unitBtn("Kg", isKg, () => switchUnit(true)),
                  const SizedBox(width: 12),
                  _unitBtn("Lbs", !isKg, () => switchUnit(false)),
                ],
              ),

              const SizedBox(height: 32),

              Text(
                "${weight.round()} ${isKg ? "kg" : "lbs"}",
                style: TextStyle(
                  color: yellow,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Slider(
                value: weight,
                min: min,
                max: max,
                activeColor: yellow,
                inactiveColor: Colors.white24,
                onChanged: (v) => setState(() => weight = v),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: yellow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            HeightPage(gender: widget.gender, weight: weight),
                      ),
                    );
                  },
                  child: const Text(
                    "NEXT →",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unitBtn(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? yellow : Colors.white24,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
