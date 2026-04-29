import 'package:flutter/widgets.dart';

Widget buildWebImage({
  required String url,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  return SizedBox(
    width: width,
    height: height,
  );
}
