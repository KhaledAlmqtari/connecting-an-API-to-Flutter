import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/network_service.dart';

// Global top banner displayed via GetMaterialApp.builder when offline
class GlobalConnectionBanner extends StatelessWidget {
  const GlobalConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final networkService = Get.find<NetworkService>();

    return Obx(() {
      if (networkService.isOnline.value) {
        return const SizedBox.shrink();
      }

      return Material(
        color: Colors.red.shade800,
        child: SafeArea(
          bottom: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.wifi_off, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Offline mode - changes are saved locally and synced automatically',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}