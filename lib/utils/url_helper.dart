// lib/utils/url_helper.dart
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:fluttertoast/fluttertoast.dart';
import 'package:url_launcher/url_launcher.dart';

/// Web ke liye:
/// dart:html import sirf web platform pe ho sakta hai
/// So use conditional import
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<void> openUrl(String url) async {
  try {
    if (kIsWeb) {
      html.window.open(url, '_blank'); // Web ke liye new tab
    } else {
      final uri = Uri.parse(url);
      if (!await launchUrl(uri)) {
        Fluttertoast.showToast(msg: 'Could not open file');
      }
    }
  } catch (e) {
    Fluttertoast.showToast(msg: 'Error opening file: $e');
    print('Error: $e');
  }
}
