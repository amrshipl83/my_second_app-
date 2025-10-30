import 'package:flutter/material.dart';
import 'package:my_second_app/constants/app_colors.dart'; 

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    // ⭐️ تحديد اللون الأساسي بناءً على الوضع الحالي ⭐️
    final Color primaryColor = Theme.of(context).primaryColor; 

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'متجر تاجر التجزئة (شراء الجملة)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              print('Logout button pressed!');
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.category, color: primaryColor, size: 80), 
              const SizedBox(height: 20),
              const Text(
                'شاشة تاجر التجزئة',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'هنا ستتمكن من شراء المنتجات بالجملة من البائع.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
