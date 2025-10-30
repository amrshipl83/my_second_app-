import 'package:flutter/material.dart';
import 'package:my_second_app/constants/app_colors.dart'; 
import 'package:my_second_app/services/auth_service.dart';
import 'package:my_second_app/screens/login_screen.dart'; 
import 'package:my_second_app/screens/add_offer_screen.dart'; 
// استيرادات Firebase Firestore
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; 

// ===============================================
// شاشة النظرة العامة (جلب البيانات الحية)
// ===============================================

class OverviewScreen extends StatefulWidget {
  @override
  _OverviewScreenState createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
  final String currency = 'ج.م'; 

  // مسار المجموعة (Collection Path)
  String get _ordersCollectionPath {
    const String appId = String.fromEnvironment('APP_ID', defaultValue: 'default-app-id');
    // نفترض وجود مجموعة "orders" في مسار البيانات العامة
    return 'artifacts/$appId/public/data/orders'; 
  }

  // دالة لجلب إجمالي الطلبات وإجمالي المبيعات والطلبات المعلقة في Stream واحد
  Stream<Map<String, dynamic>> _fetchDashboardStats() {
    // ⭐️ هذا يمثل الاستماع لتغييرات في مجموعة الطلبات ⭐️
    return _firestore.collection(_ordersCollectionPath)
      .where('sellerId', isEqualTo: _currentUserId) // فلترة حسب البائع الحالي
      .snapshots()
      .map((snapshot) {
        
        int totalOrders = snapshot.docs.length;
        double completedSales = 0.0;
        int pendingOrders = 0;
        
        for (var doc in snapshot.docs) {
          final data = doc.data();
          final String status = data['status'] ?? 'Pending';
          // نفترض وجود حقول 'status' و 'totalPrice'
          final double totalPrice = (data['totalPrice'] as num?)?.toDouble() ?? 0.0; 
          
          // إذا كان الطلب مكتملاً، أضف سعره إلى إجمالي المبيعات
          if (status == 'Completed') {
            completedSales += totalPrice;
          }
          
          // إذا كان الطلب قيد التنفيذ
          if (status == 'Pending' || status == 'Processing') {
            pendingOrders++;
          }
        }
        
        // إعادة خريطة بالبيانات الإحصائية المحسوبة
        return {
          'totalOrders': totalOrders,
          'completedSales': completedSales,
          'pendingOrders': pendingOrders,
        };
      });
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    
    // ⭐️ استخدام StreamBuilder لجلب البيانات وتحديث الـ UI تلقائياً ⭐️
    return StreamBuilder<Map<String, dynamic>>(
      stream: _fetchDashboardStats(),
      builder: (context, snapshot) {
        // قيم افتراضية حتى يتم جلب البيانات
        int totalOrders = 0;
        double completedSales = 0.0;
        int pendingOrders = 0;

        if (snapshot.connectionState == ConnectionState.waiting) {
          // يمكن وضع مؤشر تحميل فوق البطاقات إذا أردنا
        } else if (snapshot.hasData) {
          totalOrders = snapshot.data!['totalOrders'] as int;
          completedSales = snapshot.data!['completedSales'] as double;
          pendingOrders = snapshot.data!['pendingOrders'] as int;
        } else if (snapshot.hasError) {
           print('Error fetching dashboard stats: ${snapshot.error}');
           // يمكن عرض رسالة خطأ هنا
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مرحبًا بك في لوحة تحكم البائع',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor),
              ),
              const SizedBox(height: 8),
              const Text(
                'هنا تجد نظرة سريعة على مهامك اليومية.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              
              LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount;
                  double childAspectRatio;
                  
                  if (constraints.maxWidth < 600) {
                    crossAxisCount = 1; 
                    childAspectRatio = 3.5; 
                  } else if (constraints.maxWidth < 900) {
                    crossAxisCount = 2; 
                    childAspectRatio = 1.8;
                  } else {
                    crossAxisCount = 3; 
                    childAspectRatio = 1.3; 
                  }
                  
                  return GridView.count(
                    crossAxisCount: crossAxisCount, 
                    shrinkWrap: true,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: childAspectRatio,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // ⭐️ استخدام البيانات الحقيقية ⭐️
                      _buildStatCard(context, 'إجمالي الطلبات', totalOrders.toString(), Icons.shopping_basket_rounded, const Color(0xFF64B5F6), currency: ''),
                      _buildStatCard(context, 'المبيعات المكتملة', completedSales.toStringAsFixed(2), Icons.attach_money_rounded, kPrimaryColor, currency: currency),
                      _buildStatCard(context, 'الطلبات قيد التنفيذ', pendingOrders.toString(), Icons.hourglass_top_rounded, const Color(0xFFFFB74D), currency: ''),
                    ],
                  );
                },
              ),
              
              const SizedBox(height: 40),
              Text(
                'آخر الأنشطة (الطلبات الجديدة، التقييمات، تغييرات المخزون)',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
              ),
              const SizedBox(height: 15),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Theme.of(context).colorScheme.surface.withOpacity(0.5)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
                ),
                alignment: Alignment.center,
                child: const Text('سجل الأنشطة يظهر هنا (سجل المبيعات، تحديثات الحساب)...', style: TextStyle(fontSize: 14)),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color, {required String currency}) {
    // ... (بقية كود _buildStatCard لم يتغير) ...
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border(right: BorderSide(color: color, width: 6)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          // ⭐️ عرض القيمة مع العملة ⭐️
          Text(
            '$value $currency', 
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodyMedium!.color!.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}
// -----------------------------------------------------
// باقي الكود في ملف lib/screens/seller_screen.dart لم يتغير
// -----------------------------------------------------

class AvailableOffersScreen extends StatefulWidget {
  const AvailableOffersScreen({super.key});

  @override
  State<AvailableOffersScreen> createState() => _AvailableOffersScreenState();
}

class _AvailableOffersScreenState extends State<AvailableOffersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
  
  String get _offersCollectionPath {
    const String appId = String.fromEnvironment('APP_ID', defaultValue: 'default-app-id');
    return 'artifacts/$appId/public/data/offers';
  }

  Stream<QuerySnapshot> _fetchSellerOffers() {
    return _firestore
        .collection(_offersCollectionPath)
        .where('ownerId', isEqualTo: _currentUserId)
        .snapshots();
  }

  Widget _buildOffersTable(BuildContext context, List<DocumentSnapshot> documents) {
    if (documents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_2_rounded, size: 80, color: Theme.of(context).primaryColor.withOpacity(0.5)),
              const SizedBox(height: 15),
              const Text(
                'لا توجد عروض متاحة حاليًا',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 5),
              const Text(
                'قم بإضافة عرض جديد من شاشة "إضافة عرض"',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Container(
        padding: const EdgeInsets.all(25),
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000), 
          child: DataTable(
            headingRowColor: MaterialStateProperty.resolveWith((states) => Theme.of(context).primaryColor.withOpacity(0.1)),
            dataRowMaxHeight: 60,
            columnSpacing: 25,
            horizontalMargin: 15,
            columns: const [
              DataColumn(label: Text('اسم العرض', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المخزون', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              DataColumn(label: Text('السعر (ج.م)', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              DataColumn(label: Text('إجراءات', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
            ],
            rows: documents.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              
              final String name = data['name'] ?? 'عرض غير مسمى'; 
              final int stock = data['stock'] ?? 0;
              final double price = (data['price'] as num?)?.toDouble() ?? 0.0;
              final bool isActive = data['isActive'] ?? true;

              return DataRow(
                cells: [
                  DataCell(Text(name)),
                  DataCell(Center(child: Text(stock.toString()))),
                  DataCell(Center(child: Text(price.toStringAsFixed(2)))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isActive ? Colors.green.shade100 : Colors.red.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isActive ? 'متاح' : 'غير متاح',
                        style: TextStyle(color: isActive ? Colors.green.shade800 : Colors.red.shade800, fontSize: 12),
                      ),
                    ),
                  ),
                  DataCell(Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_rounded, size: 20, color: Color(0xFF64B5F6)),
                        onPressed: () {
                          print('Edit offer: ${doc.id}');
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_rounded, size: 20, color: kDangerColor),
                        onPressed: () {
                          print('Delete offer: ${doc.id}');
                        },
                      ),
                    ],
                  )),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _fetchSellerOffers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'حدث خطأ في جلب البيانات: ${snapshot.error}',
              style: TextStyle(color: kDangerColor),
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              'العروض المتاحة (${documents.length})',
              style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          ),
          body: _buildOffersTable(context, documents),
        );
      },
    );
  }
}

class SellerReportsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('شاشة التقارير', style: TextStyle(fontSize: 24, color: Theme.of(context).primaryColor)));
  }
}
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('شاشة حسابي', style: TextStyle(fontSize: 24, color: Theme.of(context).primaryColor)));
  }
}
class PlatformAccountScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('شاشة حساب المنصة', style: TextStyle(fontSize: 24, color: Theme.of(context).primaryColor)));
  }
}
class PrivacyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('شاشة الخصوصية', style: TextStyle(fontSize: 24, color: Theme.of(context).primaryColor)));
  }
}


class SellerScreen extends StatefulWidget {
  const SellerScreen({super.key});

  @override
  State<SellerScreen> createState() => _SellerScreenState();
}

class _SellerScreenState extends State<SellerScreen> {
  int _selectedIndex = 0; 

  late final List<DashboardItem> _sidebarItems;
  late final List<Widget> _contentScreens;

  @override
  void initState() {
    super.initState();
    _sidebarItems = [
      DashboardItem(title: 'نظرة عامة', icon: Icons.dashboard_rounded, screen: OverviewScreen()),
      DashboardItem(title: 'إضافة عرض', icon: Icons.add_business_rounded, screen: const AddOfferScreen()),
      DashboardItem(title: 'العروض المتاحة', icon: Icons.local_offer_rounded, screen: const AvailableOffersScreen()), 
      DashboardItem(title: 'الطلبات', icon: Icons.receipt_long_rounded, screen: const AvailableOffersScreen(), notificationCount: 3),
      DashboardItem(title: 'التقارير', icon: Icons.bar_chart_rounded, screen: SellerReportsScreen()),
      DashboardItem(title: 'حسابي', icon: Icons.account_circle_rounded, screen: ProfileScreen()),
      DashboardItem(title: 'حساب المنصة', icon: Icons.business_rounded, screen: PlatformAccountScreen()),
      DashboardItem(title: 'الخصوصية', icon: Icons.privacy_tip_rounded, screen: PrivacyScreen()),
    ];

    _contentScreens = _sidebarItems.map((item) => item.screen).toList();
  }


  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: isMobile ? AppBar(
        title: Text(_sidebarItems[_selectedIndex].title),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, 
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => Scaffold.of(context).openEndDrawer(), 
            ),
          ),
        ],
      ) : null, 

      endDrawer: isMobile ? _buildSidebarWidget(context, isDrawer: true) : null,

      body: Row(
        textDirection: TextDirection.rtl, 
        children: [
          if (!isMobile) 
            _buildSidebarWidget(context, isDrawer: false),

          Expanded(
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor, 
              child: _contentScreens[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarWidget(BuildContext context, {required bool isDrawer}) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color sidebarBg = isDarkMode ? kDarkSurfaceColor : const Color(0xFF212529); 

    if (isDrawer) {
      return Drawer(
        width: 280, 
        backgroundColor: sidebarBg,
        child: _SidebarContent(
          items: _sidebarItems,
          selectedIndex: _selectedIndex,
          onItemTapped: (index) {
            setState(() {
              _selectedIndex = index;
            });
            Navigator.pop(context);
          },
          primaryColor: primaryColor,
          isDarkMode: isDarkMode,
        ),
      );
    } 
    else {
      return Container(
        width: 260,
        decoration: BoxDecoration(
          color: sidebarBg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(-5, 0),
            ),
          ],
        ),
        child: _SidebarContent(
          items: _sidebarItems,
          selectedIndex: _selectedIndex,
          onItemTapped: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          primaryColor: primaryColor,
          isDarkMode: isDarkMode,
        ),
      );
    }
  }
}

class _SidebarContent extends StatelessWidget {
  final List<DashboardItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;
  final Color primaryColor;
  final bool isDarkMode;

  const _SidebarContent({
    required this.items,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.primaryColor,
    required this.isDarkMode,
  });

  void _logout(BuildContext context) {
    final AuthService _authService = AuthService();
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
          actions: <Widget>[
            TextButton(
              child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('تسجيل الخروج', style: TextStyle(color: kDangerColor)),
              onPressed: () async {
                Navigator.of(dialogContext).pop(); 
                await _authService.signOut();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _toggleDarkMode(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('الوضع الليلي: يتطلب تغيير الثيم في الـ Widget الرئيسية (MyApp).'), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color textColor = isDarkMode ? Colors.white70 : const Color(0xFFdee2e6);
    final Color activeBgColor = isDarkMode ? primaryColor.withOpacity(0.5) : const Color(0xFF1e7e34);

    return Column(
      children: [
        // 1. الشعار
        Padding(
          padding: const EdgeInsets.only(top: 35, bottom: 40, right: 15, left: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.category_rounded, size: 30, color: primaryColor),
              const SizedBox(width: 10),
              Text(
                'أكسب',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ),

        // 2. زر تبديل الوضع الليلي/النهاري
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextButton.icon(
            onPressed: () => _toggleDarkMode(context),
            icon: Icon(isDarkMode ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded, color: textColor, size: 20),
            label: Text(
              isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
              style: TextStyle(color: textColor, fontSize: 14),
            ),
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: textColor.withOpacity(0.5), width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
              foregroundColor: textColor.withOpacity(0.1),
            ),
          ),
        ),
        const SizedBox(height: 25),

        // 3. قائمة التنقل (الروابط)
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isSelected = index == selectedIndex;
              final bool isNewOrders = item.notificationCount > 0 && item.title == 'الطلبات';

              Color linkBgColor = Colors.transparent;
              Color linkTextColor = textColor;
              Color linkIconColor = textColor;
              
              if (isSelected) {
                linkBgColor = activeBgColor;
                linkTextColor = Colors.white;
                linkIconColor = Colors.white;
              }
              
              if (isNewOrders) {
                linkBgColor = kDangerColor;
                linkTextColor = Colors.white;
                linkIconColor = const Color(0xFFFFB74D);
              }


              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: linkBgColor,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () => onItemTapped(index),
                    borderRadius: BorderRadius.circular(8),
                    hoverColor: isNewOrders ? kDangerColor.withOpacity(0.8) : activeBgColor.withOpacity(0.7),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                      child: Row(
                        children: [
                          Icon(item.icon, size: 20, color: linkIconColor),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                color: linkTextColor,
                                fontSize: 15,
                                fontWeight: isSelected || isNewOrders ? FontWeight.w500 : FontWeight.w400,
                              ),
                            ),
                          ),
                          // شارة الإشعار
                          if (item.notificationCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: isNewOrders ? Colors.white : kDangerColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                item.notificationCount.toString(),
                                style: TextStyle(
                                  color: isNewOrders ? kDangerColor : Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // 4. قسم تسجيل الخروج
        Padding(
          padding: const EdgeInsets.only(top: 20, left: 15, right: 15),
          child: Divider(color: textColor.withOpacity(0.1), thickness: 1),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 15, bottom: 5, left: 15, right: 15),
          child: TextButton.icon(
            onPressed: () => _logout(context),
            icon: Icon(Icons.logout_rounded, color: textColor.withOpacity(0.7), size: 20),
            label: Text(
              'تسجيل الخروج',
              style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 15),
            ),
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              foregroundColor: kDangerColor.withOpacity(0.1),
            ),
          ),
        ),
      ],
    );
  }
}

class DashboardItem {
  final String title;
  final IconData icon;
  final Widget screen;
  final int notificationCount;

  DashboardItem({
    required this.title,
    required this.icon,
    required this.screen,
    this.notificationCount = 0,
  });
}
