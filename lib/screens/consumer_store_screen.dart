import 'package:flutter/material.dart';
import 'package:my_second_app/constants/app_colors.dart'; 

class ConStoreScreen extends StatelessWidget {
  const ConStoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ⭐️ تحديد اللون الأساسي بناءً على الوضع الحالي ⭐️
    final Color primaryColor = Theme.of(context).primaryColor; 

    return Scaffold(
      appBar: AppBar(
        title: const Text('متجر المستهلك', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart, color: primaryColor, size: 80), 
            const SizedBox(height: 15),
            const Text(
              'أهلاً بك، المستهلك!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'هنا سيتم عرض المنتجات للبيع المباشر.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
