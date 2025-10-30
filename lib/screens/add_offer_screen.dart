import 'package:flutter/material.dart';
import 'package:my_second_app/constants/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

// ⚠️ هام: يتم افتراض وجود المتغيرات العامة لـ Firebase ⚠️
final FirebaseFirestore _db = FirebaseFirestore.instance;
final FirebaseAuth _auth = FirebaseAuth.instance;

class AddOfferScreen extends StatefulWidget {
  const AddOfferScreen({super.key});

  @override
  State<AddOfferScreen> createState() => _AddOfferScreenState();
}

class _AddOfferScreenState extends State<AddOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  String? _selectedCategory; // لتحديد الفئة

  bool _isLoading = false;
  String? _statusMessage;
  bool _isSuccess = false;

  // قائمة الفئات الثابتة (يمكن جلبها من Firestore لاحقاً)
  final List<String> _categories = [
    'المواد الغذائية',
    'المنظفات',
    'اللحوم والدواجن',
    'المشروبات',
    'أخرى'
  ];


  // ⭐️ دالة حفظ المنتج في Firestore ⭐️
  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _statusMessage = 'الرجاء إكمال جميع الحقول المطلوبة بشكل صحيح.';
        _isSuccess = false;
      });
      return;
    }

    if (_selectedCategory == null) {
      setState(() {
        _statusMessage = 'الرجاء اختيار فئة للمنتج.';
        _isSuccess = false;
      });
      return;
    }

    // 1. الحصول على هوية البائع (UserId)
    final user = _auth.currentUser;
    if (user == null) {
      // هذه الحالة لا يجب أن تحدث إذا كان التدفق صحيحاً
      setState(() {
        _statusMessage = 'خطأ في المصادقة. الرجاء تسجيل الدخول مرة أخرى.';
        _isSuccess = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      // 2. تجهيز بيانات المنتج
      final productData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'stock': int.tryParse(_stockController.text) ?? 0,
        'category': _selectedCategory,
        'sellerId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
        // ⚠️ Placeholder لـ ImageUrl: يتم التخطيط لرفع الصور لاحقاً ⚠️
        'imageUrl': '', 
        'status': 'active', // حالة المنتج
      };

      // 3. تحديد مسار الحفظ
      // سنقوم بالحفظ في مجموعة 'products' الرئيسية وتحديد البائع عبر 'sellerId'
      final docRef = await _db.collection('products').add(productData);

      // 4. رسالة النجاح وتنظيف النموذج
      setState(() {
        _statusMessage = 'تم إضافة المنتج بنجاح! رقم المنتج: ${docRef.id}';
        _isSuccess = true;
      });
      _clearForm();

    } on FirebaseException catch (e) {
      setState(() {
        _statusMessage = 'خطأ في حفظ البيانات: ${e.message}';
        _isSuccess = false;
      });
      if (kDebugMode) {
        print('Firestore Error: $e');
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'حدث خطأ غير متوقع: $e';
        _isSuccess = false;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // دالة لتنظيف حقول النموذج
  void _clearForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _descriptionController.clear();
    _priceController.clear();
    _stockController.clear();
    setState(() {
      _selectedCategory = null;
    });
  }


  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    // final bool isDarkMode = Theme.of(context).brightness == Brightness.dark; // لم تعد مستخدمة

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إضافة عرض/منتج جديد',
            style: TextStyle(
              fontSize: 28, 
              fontWeight: FontWeight.bold, 
              color: primaryColor
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'املأ جميع تفاصيل المنتج لإنشاء عرض جديد لعملائك من التجار.',
            style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodyMedium!.color!.withOpacity(0.7)),
          ),
          const SizedBox(height: 40),

          // ⚠️ رسالة الحالة (نجاح/خطأ)
          if (_statusMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: _isSuccess ? Colors.green.withOpacity(0.1) : kDangerColor.withOpacity(0.1),
                border: Border.all(color: _isSuccess ? Colors.green : kDangerColor),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(_isSuccess ? Icons.check_circle : Icons.error, 
                       color: _isSuccess ? Colors.green : kDangerColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _statusMessage!,
                      style: TextStyle(
                        color: _isSuccess ? Colors.green : kDangerColor,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),

          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. قسم الصورة (Placeholder)
                _buildImageUploadPlaceholder(context, primaryColor),
                const SizedBox(height: 30),

                // 2. اسم المنتج
                _buildTextInputField(
                  controller: _nameController,
                  label: 'اسم المنتج',
                  icon: Icons.title_rounded,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال اسم المنتج.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 3. وصف المنتج
                _buildTextInputField(
                  controller: _descriptionController,
                  label: 'وصف المنتج',
                  icon: Icons.description_rounded,
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال وصف المنتج.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 4. السعر والكمية (في صف واحد)
                Row(
                  children: [
                    Expanded(
                      child: _buildTextInputField(
                        controller: _priceController,
                        label: 'السعر (بالجنيه المصري)',
                        icon: Icons.monetization_on_rounded,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || double.tryParse(value) == null || double.parse(value) <= 0) {
                            return 'أدخل سعراً صحيحاً.';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildTextInputField(
                        controller: _stockController,
                        label: 'الكمية المتوفرة',
                        icon: Icons.inventory_rounded,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || int.tryParse(value) == null || int.parse(value) < 0) {
                            return 'أدخل كمية متوفرة صحيحة.';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 5. اختيار الفئة (Dropdown)
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'فئة المنتج',
                    prefixIcon: Icon(Icons.category_rounded),
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                  ),
                  hint: const Text('اختر فئة المنتج'),
                  items: _categories.map((String category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category, textAlign: TextAlign.right),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'الرجاء اختيار فئة.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),

                // 6. زر الحفظ
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveProduct,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_rounded, color: Colors.white),
                  label: Text(
                    _isLoading ? 'جاري الحفظ...' : 'حفظ المنتج',
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ⭐️ ويدجت مساعدة لنمط حقل الإدخال ⭐️
  Widget _buildTextInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.right,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
      ),
      validator: validator,
    );
  }

  // ⭐️ ويدجت Placeholder لرفع الصورة (تم إصلاح خطأ dashed) ⭐️
  Widget _buildImageUploadPlaceholder(BuildContext context, Color primaryColor) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        // ⭐️ تم التغيير إلى BorderStyle.solid ⭐️
        border: Border.all(color: primaryColor.withOpacity(0.5), width: 2, style: BorderStyle.solid),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library_rounded, size: 40, color: primaryColor.withOpacity(0.7)),
          const SizedBox(height: 10),
          Text(
            'اضغط لرفع صورة المنتج (مؤقتاً)',
            style: TextStyle(color: primaryColor.withOpacity(0.7), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
