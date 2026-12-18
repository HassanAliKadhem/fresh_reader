import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:m3e_collection/m3e_collection.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../api/data.dart';
import '../api/preferences.dart';
import '../util/share.dart';
import '../util/show_error.dart';
import '../widget/transparent_container.dart';

class ArticleBottomButtons extends StatefulWidget {
  const ArticleBottomButtons({super.key});

  @override
  State<ArticleBottomButtons> createState() => _ArticleBottomButtonsState();
}

class _ArticleBottomButtonsState extends State<ArticleBottomButtons> {
  Future<(String, String)> getUrlTitle(String articleID) async {
    var res = await context.read<DataProvider>().getArticleWithContent(
      articleID,
    );
    return (res.title, res.url);
  }

  @override
  Widget build(BuildContext context) {
    int? index = context.select<DataProvider, int?>((a) => a.selectedIndex);
    if (index == null ||
        context.select<DataProvider, bool>((d) => d.searchResults == null)) {
      return Container();
    }
    String? articleID = context
        .read<DataProvider>()
        .searchResults
        ?.elementAtOrNull(index);
    if (!context.select<DataProvider, bool>(
      (a) => a.articlesMetaData.containsKey(articleID),
    )) {
      return Container();
    }
    var (_, subID, isRead, isStarred) = context
        .select<DataProvider, (int, String, bool, bool)>(
          (a) => a.articlesMetaData[articleID]!,
        );
    return TransparentContainer(
      hasBorder: false,
      child: SafeArea(
        minimum: EdgeInsets.only(top: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            ReadButton(isRead: isRead, articleID: articleID, subID: subID),
            StarButton(
              isStarred: isStarred,
              articleID: articleID,
              subID: subID,
            ),
            IconButton(
              onPressed: () {
                if (articleID != null) {
                  try {
                    getUrlTitle(articleID).then((res) {
                      launchUrl(
                        Uri.parse(res.$2),
                        mode: LaunchMode.inAppBrowserView,
                      );
                    });
                  } catch (e) {
                    showError(context, e.toString());
                  }
                }
              },
              icon: Icon(
                (Platform.isIOS || Platform.isMacOS)
                    ? CupertinoIcons.globe
                    : Icons.open_in_browser,
              ),
              tooltip: "Browser",
            ),
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () {
                    if (articleID != null) {
                      getUrlTitle(articleID).then((res) {
                        if (context.mounted) {
                          shareLink(context, res.$2, res.$1);
                        }
                      });
                    }
                  },
                  icon: Icon(
                    (Platform.isIOS || Platform.isMacOS)
                        ? CupertinoIcons.share
                        : Icons.share,
                  ),
                  tooltip: "Share",
                );
              },
            ),
            IconButton(
              onPressed: () {
                showDialog(
                  barrierDismissible: true,
                  // barrierColor: Colors.transparent,
                  context: context,
                  builder: (context) {
                    return FormattingDialog();
                  },
                );
              },
              icon: Icon(
                (Platform.isIOS || Platform.isMacOS)
                    ? CupertinoIcons.textformat
                    : Icons.text_format_rounded,
              ),
              tooltip: "Text formatting",
            ),
          ],
        ),
      ),
    );
  }
}

class ReadButton extends StatelessWidget {
  const ReadButton({
    super.key,
    required this.isRead,
    required this.articleID,
    required this.subID,
  });
  final bool isRead;
  final String? articleID;
  final String subID;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (articleID != null) {
          context.read<DataProvider>().setRead(articleID!, subID, !isRead);
        }
      },
      icon: Icon(isRead ? Icons.radio_button_off : Icons.radio_button_on),
      tooltip: isRead ? "Unread" : "Read",
    );
  }
}

class StarButton extends StatelessWidget {
  const StarButton({
    super.key,
    required this.isStarred,
    required this.articleID,
    required this.subID,
  });
  final bool isStarred;
  final String? articleID;
  final String subID;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (articleID != null) {
          context.read<DataProvider>().setStarred(
            articleID!,
            subID,
            !isStarred,
          );
        }
      },
      icon: Icon(isStarred ? Icons.star_rounded : Icons.star_border_rounded),
      tooltip: "Star",
    );
  }
}

class ArticleWebViewButtons extends StatefulWidget {
  const ArticleWebViewButtons({super.key, required this.webViewController});
  final WebViewController webViewController;

  @override
  State<ArticleWebViewButtons> createState() => _ArticleWebViewButtonsState();
}

class _ArticleWebViewButtonsState extends State<ArticleWebViewButtons> {
  int progress = 0;

  @override
  void initState() {
    super.initState();
    widget.webViewController.setNavigationDelegate(
      NavigationDelegate(
        onProgress: (newProgress) {
          if (mounted) {
            setState(() {
              progress = newProgress;
            });
          }
        },
        onNavigationRequest: (request) {
          setState(() {});
          return NavigationDecision.navigate;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int? index = context.select<DataProvider, int?>((a) => a.selectedIndex);
    if (index == null ||
        context.select<DataProvider, bool>((d) => d.searchResults == null)) {
      return Container();
    }
    String? articleID = context
        .read<DataProvider>()
        .searchResults
        ?.elementAtOrNull(index);
    if (!context.select<DataProvider, bool>(
      (a) => a.articlesMetaData.containsKey(articleID),
    )) {
      return Container();
    }
    var (_, subID, isRead, isStarred) = context
        .select<DataProvider, (int, String, bool, bool)>(
          (a) => a.articlesMetaData[articleID]!,
        );
    return Column(
      children: [
        SizedBox(
          height: 4,
          child: progress == 100
              ? LinearProgressIndicator(value: progress / 100.0)
              : null,
        ),
        SafeArea(
          minimum: EdgeInsets.only(top: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ReadButton(isRead: isRead, articleID: articleID, subID: subID),
              StarButton(
                isStarred: isStarred,
                articleID: articleID,
                subID: subID,
              ),
              FutureBuilder(
                future: widget.webViewController.canGoBack(),
                builder: (context, snapshot) {
                  return IconButton(
                    onPressed: snapshot.data == true
                        ? () {
                            widget.webViewController.goBack();
                          }
                        : null,
                    icon: Icon(
                      (Platform.isIOS || Platform.isMacOS)
                          ? CupertinoIcons.back
                          : Icons.arrow_back,
                    ),
                  );
                },
              ),
              FutureBuilder(
                future: widget.webViewController.canGoForward(),
                builder: (context, snapshot) {
                  return IconButton(
                    onPressed: snapshot.data == true
                        ? () {
                            widget.webViewController.goForward();
                          }
                        : null,
                    icon: Icon(
                      (Platform.isIOS || Platform.isMacOS)
                          ? CupertinoIcons.forward
                          : Icons.arrow_forward,
                    ),
                  );
                },
              ),
              IconButton(
                onPressed: () {
                  widget.webViewController.reload();
                },
                icon: Icon(
                  (Platform.isIOS || Platform.isMacOS)
                      ? CupertinoIcons.refresh
                      : Icons.refresh,
                ),
              ),
              Builder(
                builder: (context) {
                  return IconButton(
                    onPressed: () {
                      widget.webViewController.currentUrl().then((url) async {
                        widget.webViewController.getTitle().then((title) {
                          if (url != null) {
                            if (context.mounted) {
                              shareLink(context, url, title);
                            } else {
                              debugPrint("Context not mounted");
                            }
                          }
                        });
                      });
                    },
                    icon: Icon(
                      (Platform.isIOS || Platform.isMacOS)
                          ? CupertinoIcons.share
                          : Icons.share,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FormattingDialog extends StatelessWidget {
  const FormattingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      alignment: Alignment.bottomRight,
      scrollable: true,
      contentPadding: EdgeInsets.all(12.0),
      insetPadding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom,
        top: 16.0,
        right: 16.0,
        left: 16.0,
      ),
      // title: Text("Formatting settings"),
      content: ConstrainedBox(
        constraints: BoxConstraints.tightFor(width: 400.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: Text("Formatting Settings"),
              trailing: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close),
              ),
              contentPadding: EdgeInsetsDirectional.only(start: 16.0),
            ),
            /*
            ListTile(
              leading: Icon(Icons.font_download),
              title: Text("Font"),
              dense: true,
            ),
            (Platform.isIOS || Platform.isMacOS)
                ? CupertinoSlidingSegmentedControl(
                    groupValue: context.select<Preferences, String>(
                      (a) => a.font,
                    ),
                    thumbColor: Theme.of(context).colorScheme.onPrimary,
                    onValueChanged: (value) {
                      if (value != null) {
                        context.read<Preferences>().setFontFamily(value);
                      }
                    },
                    children: context.read<Preferences>().fonts.asMap().map(
                      (i, font) => MapEntry(
                        font,
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            font.replaceFirst(".", ""),
                            style: TextStyle(fontFamily: font),
                          ),
                        ),
                      ),
                    ),
                    proportionalWidth: true,
                  )
                : Center(
                    child: SizedBox(
                      height: 46.0,
                      child: ButtonGroupM3E(
                        selectedIndex: context.select<Preferences, int>(
                          (a) => a.fonts.indexOf(a.font),
                        ),
                        overflow: .scroll,
                        type: .connected,
                        actions: context
                            .read<Preferences>()
                            .fonts
                            .map(
                              (font) => ButtonGroupM3EAction(
                                label: Text(
                                  font.replaceFirst(".", ""),
                                  style: TextStyle(fontFamily: font),
                                ),
                                onPressed: () => context
                                    .read<Preferences>()
                                    .setFontFamily(font),
                                style:
                                    context.select<Preferences, String>(
                                          (a) => a.font,
                                        ) ==
                                        font
                                    ? .filled
                                    : .tonal,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
            const SizedBox(height: 8.0),
            */
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children:
                  [
                        [
                          Icon(Icons.font_download),
                          Text("Font"),
                          FontDropDown(),
                        ],
                        [
                          Icon(
                            (Platform.isIOS || Platform.isMacOS)
                                ? CupertinoIcons.textformat_size
                                : Icons.format_size,
                          ),
                          Text("Size"),
                          Slider.adaptive(
                            value: context
                                .select<Preferences, double>((a) => a.fontSize)
                                .roundToDouble(),
                            label: context
                                .select<Preferences, double>((a) => a.fontSize)
                                .toString(),
                            min: 10.0,
                            max: 30.0,
                            divisions: 20,
                            onChanged: (v) {
                              context.read<Preferences>().setSize(v);
                            },
                          ),
                        ],
                        [
                          Icon(
                            (Platform.isIOS || Platform.isMacOS)
                                ? CupertinoIcons.textformat_size
                                : Icons.format_size,
                          ),
                          Text("Line"),
                          Slider.adaptive(
                            value: context.select<Preferences, double>(
                              (a) => a.lineHeight,
                            ),
                            label: context
                                .select<Preferences, double>(
                                  (a) => a.lineHeight,
                                )
                                .toString(),
                            min: 1.0,
                            max: 2.0,
                            divisions: 20,
                            onChanged: (v) {
                              context.read<Preferences>().setLineHeight(v);
                            },
                          ),
                        ],
                        [
                          Icon(Icons.space_bar),
                          Text("Word"),
                          Slider.adaptive(
                            value: context.select<Preferences, double>(
                              (a) => a.wordSpacing,
                            ),
                            label: context
                                .select<Preferences, double>(
                                  (a) => a.wordSpacing,
                                )
                                .toString(),
                            min: 0.0,
                            max: 10.0,
                            divisions: 20,
                            onChanged: (v) {
                              context.read<Preferences>().setSpacing(v);
                            },
                          ),
                        ],
                      ]
                      .map(
                        (entry) => Padding(
                          padding: EdgeInsetsGeometry.only(top: 8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 60.0,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [entry[0], entry[1]],
                                ),
                              ),
                              Expanded(child: entry[2]),
                            ],
                          ),
                        ),
                      )
                      .toList(),
            ),
            const SizedBox(height: 8.0),
          ],
        ),
      ),
    );
  }
}

class FontDropDown extends StatelessWidget {
  const FontDropDown({super.key});

  @override
  Widget build(BuildContext context) {
    String selectedFont = context.select<Preferences, String>((a) => a.font);
    if (Platform.isIOS || Platform.isMacOS) {
      return CupertinoMenuAnchor(
        menuChildren: context
            .read<Preferences>()
            .fonts
            .map(
              (elm) => CupertinoMenuItem(
                child: Text(
                  elm.replaceFirst(".", ""),
                  style: TextStyle(fontFamily: elm),
                ),
                onPressed: () {
                  context.read<Preferences>().setFontFamily(elm);
                },
              ),
            )
            .toList(),
        builder: (context, controller, child) => CupertinoButton.filled(
          foregroundColor: Colors.white,
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              SizedBox(),
              Text(
                selectedFont.replaceFirst(".", ""),
                style: TextStyle(fontFamily: selectedFont),
              ),
              Icon(Icons.arrow_drop_down),
            ],
          ),
          onPressed: () => controller.open(),
        ),
      );
    }
    return Center(
      child: DropdownMenu<String>(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Theme.of(context).colorScheme.primary,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        ),
        menuStyle: MenuStyle(
          padding: const WidgetStatePropertyAll(.all(6.0)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(12.0),
            ),
          ),
          elevation: const WidgetStatePropertyAll(4.0),
        ),
        textStyle: TextStyle(
          fontFamily: selectedFont,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        trailingIcon: Icon(
          Icons.arrow_drop_down,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        selectedTrailingIcon: Icon(
          Icons.arrow_drop_down,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        initialSelection: context.read<Preferences>().font,
        dropdownMenuEntries: context
            .read<Preferences>()
            .fonts
            .map(
              (elm) => DropdownMenuEntry(
                value: elm,
                label: elm.replaceFirst(".", ""),
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(8.0),
                    ),
                  ),
                  textStyle: .all(TextStyle(fontFamily: elm)),
                ),
              ),
            )
            .toList(),
        onSelected: (value) {
          if (value != null) {
            context.read<Preferences>().setFontFamily(value);
          }
        },
      ),
    );
  }
}
