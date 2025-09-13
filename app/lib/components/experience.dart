import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class Experience extends StatelessWidget {
  final String skill;
  final int percentage;
  const Experience({super.key, required this.skill, required this.percentage});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.42,
          child: Text(
            skill,
            style: const TextStyle(
                fontSize: 13,
                overflow: TextOverflow.fade,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: Color(0xff3e3e3e)),
          ),
        ),
        SizedBox(
          height: 4.5,
          child: LinearPercentIndicator(
            width: 150,
            lineHeight: 17,
            padding: const EdgeInsets.only(left: 5),
            animation: true,
            animationDuration: 1000,
            progressColor: const Color(0xff3C3C3C),
            percent: percentage.toDouble() / 100,
            barRadius: const Radius.circular(10),
            backgroundColor: const Color(0xFFA8A8A8),
          ),
        )
      ],
    );
  }
}
