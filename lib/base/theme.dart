import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qinglong_app/base/sp_const.dart';
import 'package:qinglong_app/utils/codeeditor_theme.dart';
import 'package:qinglong_app/utils/sp_utils.dart';

var themeProvider = ChangeNotifierProvider((ref) => ThemeViewModel());

Color whiteColor = const Color(0xFFF2F2F7);

int modeDark = 2;
int modeLight = 0;
int modeWhite = 1;

Color _primaryColor = const Color(0xFF34C759);

class ThemeViewModel extends ChangeNotifier {
  late ThemeData currentTheme;

  int _themeMode = modeLight;

  Color primaryColor = _primaryColor;

  ThemeColors themeColor = LightThemeColors();

  ThemeViewModel() {
    if (SpUtil.getBool(spThemeFollowSystem, defValue: false)) {
      changeThemeWithSystemStatus();
    } else {
      _themeMode = SpUtil.getInt(spThemeStyle, defValue: SpUtil.getInt(spVIP, defValue: typeNormal) != typeNormal ? modeWhite : modeLight);
    }

    changeThemeReal(_themeMode, false);
  }

  void changeThemeWithSystemStatus([bool must = true]) {
    if (SpUtil.getBool(spThemeFollowSystem, defValue: false) == false) return;
    var brightness = SchedulerBinding.instance.window.platformBrightness;
    int theme;
    if (brightness == Brightness.dark) {
      theme = modeDark;
    } else {
      theme = SpUtil.getInt(spVIP, defValue: typeNormal) != typeNormal ? modeWhite : modeLight;
    }
    if (!must && _themeMode == theme) return;
    changeThemeReal(theme);
  }

  void changeTheme(int themeMode) {
    if (_themeMode == themeMode) return;
    changeThemeReal(themeMode);
  }

  void changeThemeReal(int themeMode, [bool notify = true]) {
    _themeMode = themeMode;
    SpUtil.putInt(spThemeStyle, _themeMode);
    if (_themeMode == modeLight) {
      currentTheme = getLightTheme();
      themeColor = LightThemeColors();
    } else if (_themeMode == modeDark) {
      currentTheme = getDartTheme();
      themeColor = DartThemeColors();
    } else {
      currentTheme = getWhiteTheme();
      themeColor = WhiteThemeColors();
    }
    if (Platform.isAndroid) {
      SystemUiOverlayStyle style;
      if (_themeMode == modeDark) {
        style = const SystemUiOverlayStyle(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.black);
      } else {
        style = const SystemUiOverlayStyle(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.white);
      }
      SystemChrome.setSystemUIOverlayStyle(style);
    }
    if (notify) {
      notifyListeners();
    }
  }

  get themeMode => _themeMode;

  ThemeData getWhiteTheme() {
    return ThemeData.light().copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      brightness: Brightness.light,
      primaryColor: _primaryColor,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      colorScheme: ColorScheme.light(
        secondary: _primaryColor,
        primary: _primaryColor,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData().copyWith(
        backgroundColor: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF2F2F7),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFAEAEB2),
        ),
        labelStyle: TextStyle(
          color: _primaryColor,
          fontSize: 14,
        ),
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFE5E5EA),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: Color(0xFF1C1C1E),
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        toolbarTextStyle: TextStyle(
          color: Color(0xFF1C1C1E),
        ),
        iconTheme: IconThemeData(
          color: Color(0xFF1C1C1E),
        ),
        actionsIconTheme: IconThemeData(
          color: Color(0xFF1C1C1E),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: Color(0xFF34C759),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      buttonTheme: ButtonThemeData(
        buttonColor: _primaryColor,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: _primaryColor,
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
        ),
        labelColor: _primaryColor,
        unselectedLabelColor: const Color(0xFF8E8E93),
        indicator: const BoxDecoration(),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
      ),
      hintColor: const Color(0xFFAEAEB2),
      dividerColor: const Color(0xFFC6C6C8),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFC6C6C8),
        thickness: 0.5,
      ),
      cardTheme: CardThemeData(
        elevation: 0.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        color: Colors.white,
        shadowColor: Colors.black.withOpacity(0.04),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        backgroundColor: Colors.white,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        ),
        backgroundColor: Colors.white,
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: MaterialStateProperty.resolveWith(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.disabled)) {
              return Colors.transparent;
            }
            if (states.contains(MaterialState.selected)) {
              return Colors.white;
            }
            return Colors.black;
          },
        ),
      ),
      cupertinoOverrideTheme: const NoDefaultCupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: Color(0xFF34C759),
        scaffoldBackgroundColor: Color(0xFFF2F2F7),
      ),
    );
  }

  ThemeData getLightTheme() {
    return ThemeData.light().copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      brightness: Brightness.light,
      primaryColor: _primaryColor,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      colorScheme: ColorScheme.light(
        secondary: _primaryColor,
        primary: _primaryColor,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData().copyWith(
        backgroundColor: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF2F2F7),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFAEAEB2),
        ),
        labelStyle: TextStyle(
          color: _primaryColor,
          fontSize: 14,
        ),
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFE5E5EA),
        contentPadding: const EdgeInsets.only(
          left: 10,
          right: 10,
          top: 8,
          bottom: 8,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        toolbarTextStyle: TextStyle(
          color: _primaryColor,
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        actionsIconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: Color(0xFF34C759),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      buttonTheme: ButtonThemeData(
        buttonColor: _primaryColor,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: _primaryColor,
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
        ),
        labelColor: _primaryColor,
        unselectedLabelColor: const Color(0xFF8E8E93),
        indicator: const BoxDecoration(),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
      ),
      hintColor: const Color(0xFFAEAEB2),
      dividerColor: const Color(0xFFC6C6C8),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFC6C6C8),
        thickness: 0.5,
      ),
      cardTheme: CardThemeData(
        elevation: 0.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        color: Colors.white,
        shadowColor: Colors.black.withOpacity(0.04),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        backgroundColor: Colors.white,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        ),
        backgroundColor: Colors.white,
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: MaterialStateProperty.resolveWith(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.disabled)) {
              return Colors.transparent;
            }
            if (states.contains(MaterialState.selected)) {
              return Colors.white;
            }
            return Colors.black;
          },
        ),
      ),
      cupertinoOverrideTheme: const NoDefaultCupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: Color(0xFF34C759),
        scaffoldBackgroundColor: Color(0xFFF2F2F7),
      ),
    );
  }

  ThemeData getDartTheme() {
    return ThemeData.dark().copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      dividerColor: const Color(0xFF38383A),
      canvasColor: const Color(0xFF000000),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF38383A),
        thickness: 0.5,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData().copyWith(
        backgroundColor: Colors.white,
      ),
      brightness: Brightness.dark,
      primaryColor: const Color(0xffffffff),
      scaffoldBackgroundColor: const Color(0xFF000000),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Color(0xffffffff),
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        toolbarTextStyle: TextStyle(
          color: _primaryColor,
        ),
        iconTheme: IconThemeData(
          color: _primaryColor,
        ),
        actionsIconTheme: IconThemeData(
          color: _primaryColor,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: Color(0xFF34C759),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      hintColor: const Color(0xFF8E8E93),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFF8E8E93),
        ),
        labelStyle: TextStyle(
          color: _primaryColor,
          fontSize: 14,
        ),
        isDense: true,
        filled: true,
        fillColor: const Color(0xFF1C1C1E),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
        ),
        labelColor: const Color(0xffffffff),
        unselectedLabelColor: const Color(0xFF8E8E93),
        indicator: const BoxDecoration(),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
      ),
      colorScheme: ColorScheme.light(
        secondary: _primaryColor,
        primary: _primaryColor,
      ),
      cardTheme: CardThemeData(
        elevation: 0.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        color: const Color(0xFF1C1C1E),
        shadowColor: Colors.black.withOpacity(0.2),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        backgroundColor: const Color(0xFF1C1C1E),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        ),
        backgroundColor: Color(0xFF1C1C1E),
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: MaterialStateProperty.resolveWith(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.disabled)) {
              return Colors.transparent;
            }
            if (states.contains(MaterialState.selected)) {
              return Colors.white;
            }
            return Colors.white;
          },
        ),
      ),
      cupertinoOverrideTheme: const NoDefaultCupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: Color(0xffffffff),
        scaffoldBackgroundColor: Colors.black,
      ),
    );
  }
}

abstract class ThemeColors {
  Color settingBgColor();

  Color bg2Color();

  Color blackAndWhite();

  Color codeBgColor();

  Color pinedAndWhite();

  Color settingBordorColor();

  Color titleColor();

  Color title2Color();

  Color hintColor();

  Color descColor();

  Color filterColor();

  Color tabBarColor();

  Color pinColor();

  Color searchBgColor();

  Color buttonBgColor();

  Color segmentedUnCheckBg();

  Color otherFuncBg();

  Map<String, TextStyle> codeEditorTheme();

  List<Color> appBarBg();
}

class LightThemeColors extends ThemeColors {
  @override
  Color titleColor() {
    return const Color(0xFF1C1C1E);
  }

  @override
  Color pinColor() {
    return const Color(0xFFF2F2F7);
  }

  @override
  Map<String, TextStyle> codeEditorTheme() {
    return qinglongLightTheme;
  }

  @override
  Color descColor() {
    return const Color(0xFF8E8E93);
  }

  @override
  Color settingBgColor() {
    return Colors.white;
  }

  @override
  Color buttonBgColor() {
    return _primaryColor;
  }

  @override
  Color settingBordorColor() {
    return const Color(0xFFC6C6C8);
  }

  @override
  Color tabBarColor() {
    return const Color(0xFFE5E5EA);
  }

  @override
  List<Color> appBarBg() {
    return [
      const Color(0xFF34C759),
      const Color(0xFF30B350),
    ];
  }

  @override
  Color blackAndWhite() {
    return Colors.white;
  }

  @override
  Color filterColor() {
    return const Color(0xFF636366);
  }

  @override
  Color title2Color() {
    return const Color(0xFF1C1C1E);
  }

  @override
  Color hintColor() {
    return const Color(0xFFAEAEB2);
  }

  @override
  Color bg2Color() {
    return const Color(0xFFF2F2F7);
  }

  @override
  Color segmentedUnCheckBg() {
    return const Color(0xFFE5E5EA);
  }

  @override
  Color pinedAndWhite() {
    return const Color(0xFFF2F2F7);
  }

  @override
  Color searchBgColor() {
    return const Color(0xFFE5E5EA);
  }

  @override
  Color otherFuncBg() {
    return Colors.white;
  }

  @override
  Color codeBgColor() {
    return const Color(0xffffffff);
  }
}

class WhiteThemeColors extends ThemeColors {
  @override
  Color titleColor() {
    return const Color(0xFF1C1C1E);
  }

  @override
  Color codeBgColor() {
    return const Color(0xffffffff);
  }

  @override
  Color pinColor() {
    return const Color(0xFFF2F2F7);
  }

  @override
  Color searchBgColor() {
    return const Color(0xFFE5E5EA);
  }

  @override
  Color otherFuncBg() {
    return Colors.white;
  }

  @override
  Map<String, TextStyle> codeEditorTheme() {
    return qinglongLightTheme;
  }

  @override
  Color descColor() {
    return const Color(0xFF8E8E93);
  }

  @override
  Color pinedAndWhite() {
    return const Color(0xFFF2F2F7);
  }

  @override
  Color settingBgColor() {
    return Colors.white;
  }

  @override
  Color buttonBgColor() {
    return _primaryColor;
  }

  @override
  Color settingBordorColor() {
    return const Color(0xFFC6C6C8);
  }

  @override
  Color tabBarColor() {
    return const Color(0xFFE5E5EA);
  }

  @override
  List<Color> appBarBg() {
    return [
      const Color(0xFF34C759),
      const Color(0xFF30B350),
    ];
  }

  @override
  Color blackAndWhite() {
    return Colors.white;
  }

  @override
  Color filterColor() {
    return const Color(0xFF636366);
  }

  @override
  Color title2Color() {
    return const Color(0xFF1C1C1E);
  }

  @override
  Color hintColor() {
    return const Color(0xFFAEAEB2);
  }

  @override
  Color bg2Color() {
    return const Color(0xFFF2F2F7);
  }

  @override
  Color segmentedUnCheckBg() {
    return const Color(0xFFE5E5EA);
  }
}

class DartThemeColors extends ThemeColors {
  @override
  Color hintColor() {
    return const Color(0xFF8E8E93);
  }

  @override
  Color title2Color() {
    return const Color(0xffffffff);
  }

  @override
  Color filterColor() {
    return const Color(0xffffffff);
  }

  @override
  Color pinedAndWhite() {
    return pinColor();
  }

  @override
  Color blackAndWhite() {
    return const Color(0xFF000000);
  }

  @override
  Color titleColor() {
    return Colors.white;
  }

  @override
  Color pinColor() {
    return const Color(0xFF1C1C1E);
  }

  @override
  Map<String, TextStyle> codeEditorTheme() {
    return qinglongDarkTheme;
  }

  @override
  Color descColor() {
    return const Color(0xFF8E8E93);
  }

  @override
  Color settingBgColor() {
    return const Color(0xFF000000);
  }

  @override
  Color buttonBgColor() {
    return const Color(0xFF2C2C2E);
  }

  @override
  Color settingBordorColor() {
    return const Color(0xFF38383A);
  }

  @override
  Color tabBarColor() {
    return const Color(0xFF000000);
  }

  @override
  List<Color> appBarBg() {
    return [const Color(0xFF000000)];
  }

  @override
  Color searchBgColor() {
    return const Color(0xFF1C1C1E);
  }

  @override
  Color bg2Color() {
    return const Color(0xFF000000);
  }

  @override
  Color otherFuncBg() {
    return Colors.transparent;
  }

  @override
  Color segmentedUnCheckBg() {
    return const Color(0xFF1C1C1E);
  }

  @override
  Color codeBgColor() {
    return const Color(0xFF000000);
  }
}
