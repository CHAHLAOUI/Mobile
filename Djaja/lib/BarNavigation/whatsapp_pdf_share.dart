import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppPdfShare {
  
  // Method 1: Direct WhatsApp sharing with file
  static Future<void> shareToWhatsApp({
    required BuildContext context,
    required File pdfFile,
    required String clientName,
    String? phoneNumber,
  }) async {
    try {
      // Create a custom message
      String message = '''
🔸 جدول بيانات العميل 🔸
📋 العميل: $clientName
📅 التاريخ: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}
📊 الملف مرفق أدناه
      ''';

      // Try direct WhatsApp sharing
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        await _shareToSpecificWhatsAppContact(pdfFile, message, phoneNumber);
      } else {
        await _shareToWhatsAppGeneral(pdfFile, message);
      }
      
    } catch (e) {
      print("❌ خطأ في مشاركة WhatsApp: $e");
      // Fallback to general sharing
      await _fallbackShare(context, pdfFile, clientName);
    }
  }

  // Method 2: Share to specific WhatsApp contact
  static Future<void> _shareToSpecificWhatsAppContact(
    File pdfFile, 
    String message, 
    String phoneNumber
  ) async {
    try {
      // Clean phone number (remove spaces, dashes, etc.)
      String cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      // Add country code if missing (assuming Morocco +212)
      if (!cleanPhone.startsWith('+')) {
        if (cleanPhone.startsWith('0')) {
          cleanPhone = '+212${cleanPhone.substring(1)}';
        } else {
          cleanPhone = '+212$cleanPhone';
        }
      }

      // Create WhatsApp URL
      String whatsappUrl = 'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';
      
      // Launch WhatsApp first
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(Uri.parse(whatsappUrl));
        
        // Wait a moment then share the file
        await Future.delayed(const Duration(seconds: 2));
        await Share.shareXFiles([XFile(pdfFile.path)]);
      } else {
        throw Exception('WhatsApp not installed');
      }
      
    } catch (e) {
      print("❌ خطأ في مشاركة WhatsApp المباشرة: $e");
      await _shareToWhatsAppGeneral(pdfFile, message);
    }
  }

  // Method 3: General WhatsApp sharing
  static Future<void> _shareToWhatsAppGeneral(File pdfFile, String message) async {
    try {
      // Share with WhatsApp package identifier
      await Share.shareXFiles(
        [XFile(pdfFile.path)],
        text: message,
        subject: 'جدول بيانات العميل',
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 100, 100),
      );
    } catch (e) {
      print("❌ خطأ في المشاركة العامة: $e");
      rethrow;
    }
  }

  // Method 4: Fallback sharing method
  static Future<void> _fallbackShare(
    BuildContext context, 
    File pdfFile, 
    String clientName
  ) async {
    try {
      // Show dialog with sharing options
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text('مشاركة الملف'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('اختر طريقة المشاركة:'),
                  const SizedBox(height: 20),
                  
                  // WhatsApp option
                  ListTile(
                    leading: const Icon(Icons.message, color: Colors.green),
                    title: const Text('WhatsApp'),
                    onTap: () async {
                      Navigator.pop(context);
                      await _directWhatsAppShare(pdfFile, clientName);
                    },
                  ),
                  
                  // General share option
                  ListTile(
                    leading: const Icon(Icons.share, color: Colors.blue),
                    title: const Text('مشاركة عامة'),
                    onTap: () async {
                      Navigator.pop(context);
                      await Share.shareXFiles([XFile(pdfFile.path)]);
                    },
                  ),
                  
                  // Copy path option
                  ListTile(
                    leading: const Icon(Icons.copy, color: Colors.orange),
                    title: const Text('نسخ مسار الملف'),
                    onTap: () {
                      Navigator.pop(context);
                      _copyFilePath(context, pdfFile.path);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ خطأ في المشاركة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Method 5: Direct WhatsApp app launch
  static Future<void> _directWhatsAppShare(File pdfFile, String clientName) async {
    try {
      // Try to open WhatsApp directly
      const String whatsappPackage = 'com.whatsapp';
      const String whatsappBusinessPackage = 'com.whatsapp.w4b';
      
      // Check if WhatsApp is installed
      bool whatsappInstalled = await _isAppInstalled(whatsappPackage);
      bool whatsappBusinessInstalled = await _isAppInstalled(whatsappBusinessPackage);
      
      if (whatsappInstalled || whatsappBusinessInstalled) {
        // Share the file
        await Share.shareXFiles(
          [XFile(pdfFile.path)],
          text: 'جدول بيانات العميل: $clientName',
        );
      } else {
        throw Exception('WhatsApp غير مثبت');
      }
    } catch (e) {
      print("❌ خطأ في فتح WhatsApp: $e");
      // Fallback to general share
      await Share.shareXFiles([XFile(pdfFile.path)]);
    }
  }

  // Helper method to check if app is installed
  static Future<bool> _isAppInstalled(String packageName) async {
    try {
      if (Platform.isAndroid) {
        // For Android, try to launch the app
        final Uri uri = Uri.parse('package:$packageName');
        return await canLaunchUrl(uri);
      } else if (Platform.isIOS) {
        // For iOS, check WhatsApp URL scheme
        final Uri uri = Uri.parse('whatsapp://');
        return await canLaunchUrl(uri);
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Helper method to copy file path
  static void _copyFilePath(BuildContext context, String filePath) {
    // You can implement clipboard functionality here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('مسار الملف: $filePath'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'موافق',
          onPressed: () {},
        ),
      ),
    );
  }

  // Method 6: Enhanced WhatsApp sharing with retry mechanism
  static Future<void> shareWithRetry({
    required BuildContext context,
    required File pdfFile,
    required String clientName,
    String? phoneNumber,
    int maxRetries = 3,
  }) async {
    int attempts = 0;
    
    while (attempts < maxRetries) {
      try {
        await shareToWhatsApp(
          context: context,
          pdfFile: pdfFile,
          clientName: clientName,
          phoneNumber: phoneNumber,
        );
        
        // If successful, show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('✅ تم إرسال الملف بنجاح'),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
        return; // Success, exit the retry loop
        
      } catch (e) {
        attempts++;
        print("❌ محاولة $attempts فشلت: $e");
        
        if (attempts >= maxRetries) {
          // Final attempt failed, show error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ فشل في المشاركة بعد $maxRetries محاولات'),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'إعادة المحاولة',
                onPressed: () {
                  shareWithRetry(
                    context: context,
                    pdfFile: pdfFile,
                    clientName: clientName,
                    phoneNumber: phoneNumber,
                  );
                },
              ),
            ),
          );
        } else {
          // Wait before retry
          await Future.delayed(Duration(seconds: attempts));
        }
      }
    }
  }
}
