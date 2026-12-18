import 'dart:io';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/widgets.dart';

import 'data_types.dart';
import 'database.dart';

class Preferences extends ChangeNotifier {
  final StorageSqlite database;

  double fontSize = 14.0;
  double wordSpacing = 0.0;
  double lineHeight = 1.5;
  late String font = fonts.first;
  List<String> fonts = [
    ...(Platform.isIOS || Platform.isMacOS)
        ? [".SF UI Text", "Arial"]
        : ["Roboto"],
    "Courier",
    "Times New Roman",
  ];
  bool isLetterHighlight = false;
  int? readDuration;
  int? starDuration;
  bool markReadWhenOpen = true;
  bool openInBrowser = false;
  bool useWebView = false;
  bool showAll = false;
  bool showLastSync = false;
  int themeIndex = 2;
  bool themeDynamic = !Platform.isIOS; // default to false on ios
  int themeColor = 0xFF673AB7;
  Sorting sorting = .date;

  Preferences(this.database);

  Future<void> load() async {
    fontSize = (await _tryGetDouble("format_fontSize")) ?? fontSize;
    wordSpacing = (await _tryGetDouble("format_wordSpacing")) ?? wordSpacing;
    lineHeight = (await _tryGetDouble("format_lineHeight")) ?? lineHeight;
    font = await database.getPreference("format_font") ?? font;
    if (!fonts.contains(font)) {
      // check if font is not available
      font = fonts.first;
    }
    isLetterHighlight =
        (await _tryGetBool("format_bionic")) ?? isLetterHighlight;
    markReadWhenOpen =
        (await _tryGetBool("read_when_open")) ?? markReadWhenOpen;
    showLastSync = (await _tryGetBool("show_last_sync")) ?? showAll;
    openInBrowser = (await _tryGetBool("open_in_browser")) ?? openInBrowser;
    useWebView = (await _tryGetBool("use_web_view")) ?? useWebView;
    showAll = (await _tryGetBool("show_all")) ?? showAll;
    themeDynamic = (await _tryGetBool("theme_mode")) ?? themeDynamic;
    themeIndex = (await _tryGetInt("theme_index")) ?? themeIndex;
    themeColor = (await _tryGetInt("theme_color")) ?? themeColor;
    readDuration = (await _tryGetInt("read_duration"));
    starDuration = (await _tryGetInt("star_duration"));
    sorting = switch ((await database.getPreference("sorting"))) {
      "1" => .dateDesc,
      "2" => .fresh,
      "3" => .freshDesc,
      _ => .date,
    };
    // debugPrint("readDuration: $readDuration");
    if (readDuration != null && readDuration != -1) {
      // delete old image caches
      debugPrint("Clear cache older than $readDuration days.");
      clearDiskCachedImages(duration: Duration(days: readDuration!))
          .then((done) {
            debugPrint("Clear cache successful: $done");
          });
    }
  }

  void save() {
    database.setPreference("format_fontSize", fontSize.toString());
    database.setPreference("format_wordSpacing", wordSpacing.toString());
    database.setPreference("format_lineHeight", lineHeight.toString());
    database.setPreference("format_font", font);
    setBool("format_letterHighlight", isLetterHighlight);
    setBool("read_when_open", markReadWhenOpen);
    setBool("show_last_sync", showLastSync);
    setBool("open_in_browser", openInBrowser);
    setBool("use_web_view", useWebView);
    setBool("show_all", showAll);
    setBool("theme_mode", themeDynamic);
    database.setPreference("theme_index", themeIndex.toString());
    database.setPreference("theme_color", themeColor.toString());
    database.setPreference("read_duration", readDuration.toString());
    database.setPreference("star_duration", starDuration.toString());
    database.setPreference(
      "sorting",
      switch (sorting) {
        .date => 0,
        .dateDesc => 1,
        .fresh => 2,
        .freshDesc => 3,
      }.toString(),
    );
  }

  Future<double?> _tryGetDouble(String key) async {
    return double.tryParse(await database.getPreference(key) ?? "");
  }

  Future<int?> _tryGetInt(String key) async {
    return int.tryParse(await database.getPreference(key) ?? "");
  }

  Future<bool?> _tryGetBool(String key) async {
    String? val = await database.getPreference(key);
    if (val == null) {
      return null;
    } else {
      return val == "true";
    }
  }

  Future<void> setBool(String key, bool value) async {
    await database.setPreference(key, value ? "true" : "false");
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    save();
  }

  void setMarkReadWhenOpen(bool val) {
    markReadWhenOpen = val;
    notifyListeners();
  }

  void setShowLastSync(bool val) {
    showLastSync = val;
    notifyListeners();
  }

  void setOpenInBrowser(bool val) {
    openInBrowser = val;
    notifyListeners();
  }

  void setUseWebView(bool val) {
    useWebView = val;
    notifyListeners();
  }

  void setShowAll(bool val) {
    showAll = val;
    notifyListeners();
  }

  void setThemeIndex(int index) {
    themeIndex = index;
    notifyListeners();
  }

  void setThemeMode(bool useDynamic) {
    themeDynamic = useDynamic;
    notifyListeners();
  }

  void setThemeColor(Color color) {
    themeColor = color.toARGB32();
    notifyListeners();
  }

  void setReadDuration(int? duration) {
    readDuration = duration;
    notifyListeners();
  }

  void setStarDuration(int? duration) {
    starDuration = duration;
    notifyListeners();
  }

  void setSize(double newSize) {
    fontSize = newSize;
    notifyListeners();
  }

  void setSpacing(double newSpacing) {
    wordSpacing = newSpacing;
    notifyListeners();
  }

  void setLineHeight(double newHeight) {
    lineHeight = newHeight;
    notifyListeners();
  }

  void setFontFamily(String newFont) {
    font = newFont;
    notifyListeners();
  }

  void setIsLetterHighlight(bool newIs) {
    isLetterHighlight = newIs;
    notifyListeners();
  }

  void setSorting(Sorting sort) {
    sorting = sort;
    notifyListeners();
  }
}
