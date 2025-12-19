import 'package:flutter/material.dart';

class VolumeUpDownWidget extends StatelessWidget {
  final double? sliderValue;
  final Function(double)? onChangeVolume;
  const VolumeUpDownWidget({super.key, this.onChangeVolume, this.sliderValue});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
          height: 300,
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.green,
                inactiveTrackColor: Colors.white,
                trackHeight: 10.0,
                thumbColor: Colors.green,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayColor: Colors.red.withOpacity(0.2),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                value: sliderValue ?? 0.0,
                min: 0,
                max: 10,
                label: (sliderValue ?? 0.0).toStringAsFixed(0),
                onChanged: onChangeVolume,
              ),
            ),
          )),
    );
  }
}
