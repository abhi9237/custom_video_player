import 'package:flutter/material.dart';
import 'package:screen_brightness/screen_brightness.dart';

// class RotatingBrightnessWidget extends StatefulWidget {
//   final double? rotationTurns;
//   const RotatingBrightnessWidget({super.key,this.rotationTurns});
//
//   @override
//   _RotatingBrightnessWidgetState createState() =>
//       _RotatingBrightnessWidgetState();
// }
//
// class _RotatingBrightnessWidgetState extends State<RotatingBrightnessWidget> {
//
//
//   @override
//   void initState() {
//     super.initState();
//
//   }
//
//
//
//   Future<void> _onChangeBrightness(double value) async {
//     try {
//       final newBrightness = value / 10;
//
//       // Rotation logic
//       if (value > previousValue) {
//         rotationTurns += 0.10; // clockwise
//       } else {
//         rotationTurns -= 0.10; // anti-clockwise
//       }
//
//       previousValue = value;
//
//       await ScreenBrightness.instance
//           .setSystemScreenBrightness(newBrightness);
//
//       setState(() {
//         brightnessSlider = value;
//       });
//     } catch (e) {
//       debugPrint("Brightness error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedRotation(
//       turns: rotationTurns,
//       duration: const Duration(milliseconds: 200),
//       child: const Icon(
//         Icons.brightness_6_rounded,
//         size: 20,
//         color: Colors.white,
//       ),
//     );
//   }
// }

class RotatingBrightnessWidget extends StatelessWidget {
  final double rotationTurns;
  const RotatingBrightnessWidget({super.key,required this.rotationTurns});

  @override
  Widget build(BuildContext context) {
    return  AnimatedRotation(
      turns: rotationTurns ,
      duration: const Duration(milliseconds: 200),
      child: const Icon(
        Icons.brightness_6_rounded,
        size: 20,
        color: Colors.white,
      ),
    );
  }
}

