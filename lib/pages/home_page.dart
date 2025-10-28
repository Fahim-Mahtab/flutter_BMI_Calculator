import 'package:flutter/material.dart';
import '../widgets/custom_textfield.dart';

enum HeightType { cm, meter, feetInch }

enum WeightType { kg, pound }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HeightType heightType = HeightType.cm;
  WeightType weightType = WeightType.kg;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController cmController = TextEditingController();
  final TextEditingController meterController = TextEditingController();
  final TextEditingController feetController = TextEditingController();
  final TextEditingController inchController = TextEditingController();

  double? bmiResult;
  String? bmiCategory;

  @override
  void dispose() {
    weightController.dispose();
    cmController.dispose();
    meterController.dispose();
    feetController.dispose();
    inchController.dispose();
    super.dispose();
  }

  double convertPoundToKg(double pound) => pound * 0.453592;
  double convertCmToMeter(double cm) => cm / 100;
  double convertFeetInchToMeter(double feet, double inch) {
    if (inch >= 12) {
      feet += inch ~/ 12;
      inch = inch % 12;
    }
    double totalInch = (feet * 12) + inch;
    return totalInch * 0.0254;
  }

  double calculateBMI(double weightKg, double heightMeter) {
    double heightSquare = heightMeter * heightMeter;
    double bmi = weightKg / heightSquare;
    return bmi;
  }

  String getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Underweight (কম ওজন)';
    if (bmi < 24.9) return 'Normal (স্বাভাবিক)';
    if (bmi < 29.9) return 'Overweight (অতিরিক্ত ওজন)';
    return 'Obese (স্থূল)';
  }

  Color getBMIColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 24.9) return Colors.green;
    if (bmi < 29.9) return Colors.orange;
    return Colors.red;
  }

  void calculateBMIValue() {
    final weightText = weightController.text.trim();
    if (weightText.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter your weight")));
      return;
    }

    final weight = double.parse(weightText);
    double? heightMeter;

    if (heightType == HeightType.cm) {
      heightMeter = convertCmToMeter(double.parse(cmController.text.trim()));
    } else if (heightType == HeightType.meter) {
      heightMeter = double.parse(meterController.text.trim());
    } else {
      final feet = double.parse(feetController.text.trim());
      final inch = double.parse(inchController.text.trim());
      heightMeter = convertFeetInchToMeter(feet, inch);
    }

    final double weightKg = (weightType == WeightType.pound)
        ? convertPoundToKg(weight)
        : weight;

    final bmi = calculateBMI(weightKg, heightMeter);
    setState(() {
      bmiResult = bmi;
      bmiCategory = getBMICategory(bmi);

      // Clear inputs
      weightController.clear();
      cmController.clear();
      meterController.clear();
      feetController.clear();
      inchController.clear();
    });
  }

  void resetAll() {
    setState(() {
      bmiResult = null;
      bmiCategory = null;
      weightController.clear();
      cmController.clear();
      meterController.clear();
      feetController.clear();
      inchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF191970),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000033),
        title: const Text(
          'BMI Calculator',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              controller: weightController,
              hintText: "Enter your weight",
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: 300,
              child: SegmentedButton<WeightType>(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color?>((
                    states,
                  ) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.orange;
                    }
                    return Colors.white;
                  }),
                ),
                segments: const [
                  ButtonSegment(
                    value: WeightType.kg,
                    label: Text('KG', style: TextStyle(color: Colors.black)),
                  ),
                  ButtonSegment(
                    value: WeightType.pound,
                    label: Text(
                      'Pound (lb)',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
                selected: {weightType},
                onSelectionChanged: (value) {
                  setState(() => weightType = value.first);
                },
              ),
            ),
            const SizedBox(height: 25),

            const Text(
              "Height Unit",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 350,
              child: SegmentedButton<HeightType>(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color?>((
                    states,
                  ) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.orange;
                    }
                    return Colors.white;
                  }),
                ),
                segments: const [
                  ButtonSegment(
                    value: HeightType.cm,
                    label: Text('CM', style: TextStyle(color: Colors.black)),
                  ),
                  ButtonSegment(
                    value: HeightType.meter,
                    label: Text('Meter', style: TextStyle(color: Colors.black)),
                  ),
                  ButtonSegment(
                    value: HeightType.feetInch,
                    label: Text(
                      'Feet/Inch',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
                selected: {heightType},
                onSelectionChanged: (value) {
                  setState(() => heightType = value.first);
                },
              ),
            ),
            const SizedBox(height: 25),
            if (heightType == HeightType.cm)
              CustomTextField(
                controller: cmController,
                hintText: "Enter your height (CM)",
              )
            else if (heightType == HeightType.meter)
              CustomTextField(
                controller: meterController,
                hintText: "Enter your height (Meter)",
              )
            else
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: feetController,
                      hintText: "Feet",
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomTextField(
                      controller: inchController,
                      hintText: "Inch",
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: calculateBMIValue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                    ),
                    child: const Text(
                      "Calculate BMI",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: resetAll,
                    child: const Text(
                      "Reset",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            if (bmiResult != null && bmiResult! > 0)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        "Your BMI: ${bmiResult!.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.cyan,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Chip(
                        label: Text(
                          bmiCategory!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        backgroundColor: getBMIColor(bmiResult!),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
