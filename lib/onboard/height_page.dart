import 'package:flutter/material.dart';
import '../bmi/bmi_page.dart';

class HeightPage extends StatefulWidget {
  final String gender;
  final double weight;

  const HeightPage({super.key, required this.gender, required this.weight});

  @override
  State<HeightPage> createState() => _HeightPageState();
}

class _HeightPageState extends State<HeightPage> {
  double height = 170;
  bool isCm = true;

  final Color bgColor = const Color(0xFF1E2328);
  final Color yellow = const Color(0xFFF5C518);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              /// BACK ARROW → WEIGHT PAGE
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              const Spacer(),

              const Text(
                "What's your height?",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _unitButton('Ft', !isCm),
                  const SizedBox(width: 10),
                  _unitButton('Cm', isCm),
                ],
              ),

              const SizedBox(height: 40),

              Text(
                isCm
                    ? '${height.toInt()} cm'
                    : '${(height / 30.48).toStringAsFixed(1)} ft',
                style: TextStyle(
                  color: yellow,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Slider(
                value: height,
                min: 120,
                max: 220,
                activeColor: yellow,
                inactiveColor: Colors.grey,
                onChanged: (v) => setState(() => height = v),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: yellow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BmiPage(
                          gender: widget.gender,
                          weight: widget.weight,
                          height: height,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'CALCULATE BMI →',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unitButton(String text, bool selected) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? yellow : Colors.grey.shade800,
        foregroundColor: Colors.black,
      ),
      onPressed: () => setState(() => isCm = text == 'Cm'),
      child: Text(text),
    );
  }
}
