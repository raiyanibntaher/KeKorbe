import 'package:flutter/material.dart';

import '../../../utils/constants/sizes.dart';

class TSpacingStyle {
  static const EdgeInsetsGeometry paddingWithAppBarHeight = EdgeInsets.only(
    top: Tsizes.appBarHeight,
    left: Tsizes.defaultSpace,
    bottom: Tsizes.defaultSpace,
    right: Tsizes.defaultSpace,
  );
  static const EdgeInsetsGeometry paddingWithDefaultWidth = EdgeInsets.only(
    left: Tsizes.defaultSpace,
    right: Tsizes.defaultSpace,
  );

  static const EdgeInsetsGeometry paddingOnlyVertical = EdgeInsets.symmetric(
    vertical: Tsizes.defaultSpace,
  );

  static const EdgeInsetsGeometry paddingWithDefaultHeight = EdgeInsets.only(
    top: Tsizes.defaultSpace,
    left: Tsizes.defaultSpace,
    bottom: Tsizes.defaultSpace,
    right: Tsizes.defaultSpace,
  );
}
