import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'app_colors.dart';

class Helpers {
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy • h:mm a').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = (bytes > 0) ? (bytes.toString().length - 1) ~/ 3 : 0;
    if (i >= suffixes.length) i = suffixes.length - 1;
    final size = bytes / (1 << (10 * i));
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  static void copyToClipboard(BuildContext context, String text, {String message = 'Copied to clipboard!'}) {
    Clipboard.setData(ClipboardData(text: text));
    showSnackBar(context, message, isSuccess: true);
  }

  static Future<void> shareText(String text, {String? subject}) async {
    // ignore: deprecated_member_use
    await Share.share(text, subject: subject);
  }

  static Future<void> shareFile(String filePath, {String? text, String? subject}) async {
    // ignore: deprecated_member_use
    await Share.shareXFiles([XFile(filePath)], text: text, subject: subject);
  }

  static void showSnackBar(BuildContext context, String message, {bool isSuccess = false, bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle_rounded : (isError ? Icons.error_outline_rounded : Icons.info_outline_rounded),
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: isSuccess ? AppColors.success : (isError ? AppColors.error : AppColors.darkSurfaceVariant),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
