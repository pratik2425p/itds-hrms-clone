import 'dart:async';
import 'package:flutter/foundation.dart';
import '../web_file_downloader.dart';

void platformDownloadString({
  required String content,
  required String filename,
  String mimeType = 'text/plain;charset=utf-8',
}) {
  debugPrint('downloadString not supported on non-web platforms ($filename)');
}

void platformPrintHtml(String htmlContent) {
  debugPrint('printHtml not supported on non-web platforms');
}

Future<WebPickedFile?> platformPickFile({List<String>? acceptedExtensions}) async {
  debugPrint('pickFile stub on non-web platform');
  return null;
}
