import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;
import '../web_file_downloader.dart';

void platformDownloadString({
  required String content,
  required String filename,
  String mimeType = 'text/plain;charset=utf-8',
}) {
  try {
    final bytes = utf8.encode(content);
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: mimeType),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = filename;
    anchor.click();
    web.URL.revokeObjectURL(url);
  } catch (e) {
    debugPrint('Failed to download file in web: $e');
  }
}

void platformPrintHtml(String htmlContent) {
  try {
    final printableContent = htmlContent.contains('</body>')
        ? htmlContent.replaceFirst('</body>', '''
<script>
  window.addEventListener('load', function() {
    setTimeout(function() {
      window.focus();
      window.print();
    }, 400);
  });
</script>
</body>''')
        : htmlContent;

    final bytes = utf8.encode(printableContent);
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'text/html;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    web.window.open(url, '_blank');
  } catch (e) {
    debugPrint('Failed to open print dialog: $e');
  }
}

Future<WebPickedFile?> platformPickFile({List<String>? acceptedExtensions}) {
  final completer = Completer<WebPickedFile?>();
  final uploadInput = web.HTMLInputElement()..type = 'file';

  if (acceptedExtensions != null && acceptedExtensions.isNotEmpty) {
    uploadInput.accept =
        acceptedExtensions.map((e) => e.startsWith('.') ? e : '.$e').join(',');
  }

  uploadInput.click();

  uploadInput.onChange.listen((event) {
    final files = uploadInput.files;
    if (files != null && files.length > 0) {
      final file = files.item(0);
      if (file != null) {
        final reader = web.FileReader();
        reader.onLoadEnd.listen((e) {
          final result = reader.result;
          completer.complete(WebPickedFile(
            name: file.name,
            size: file.size,
            dataUrl: (result as JSString?)?.toDart,
          ));
        });
        reader.readAsDataURL(file);
        return;
      }
    }
    completer.complete(null);
  });

  return completer.future;
}
