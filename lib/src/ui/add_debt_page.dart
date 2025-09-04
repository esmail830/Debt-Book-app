import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories.dart';
import 'theme.dart';

class AddDebtPage extends ConsumerStatefulWidget {
  const AddDebtPage({super.key});
  @override
  ConsumerState<AddDebtPage> createState() => _AddDebtPageState();
}

class _AddDebtPageState extends ConsumerState<AddDebtPage> {
  final _form = GlobalKey<FormState>();
  final _contactNameCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  String _type = 'credit';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final repo = DebtRepo(ref.read(dbProvider));
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('إضافة دين جديد'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // بطاقة معلومات الدين
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            AppIcons.debt,
                            color: AppTheme.primaryColor,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'معلومات الدين',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // نوع الدين
                      Text(
                        'نوع الدين',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _type = 'credit'),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  bottomLeft: Radius.circular(8),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: _type == 'credit' 
                                        ? AppTheme.successColor 
                                        : Colors.transparent,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      bottomLeft: Radius.circular(8),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        AppIcons.credit,
                                        color: _type == 'credit' 
                                            ? Colors.white 
                                            : AppTheme.successColor,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'دين لك',
                                        style: TextStyle(
                                          color: _type == 'credit' 
                                              ? Colors.white 
                                              : AppTheme.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _type = 'debit'),
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(8),
                                  bottomRight: Radius.circular(8),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: _type == 'debit' 
                                        ? AppTheme.errorColor 
                                        : Colors.transparent,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        AppIcons.debit,
                                        color: _type == 'debit' 
                                            ? Colors.white 
                                            : AppTheme.errorColor,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'دين عليك',
                                        style: TextStyle(
                                          color: _type == 'debit' 
                                              ? Colors.white 
                                              : AppTheme.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // اسم جهة الاتصال (اختياري)
                      TextFormField(
                        controller: _contactNameCtrl,
                        decoration: InputDecoration(
                          labelText: 'اسم جهة الاتصال (اختياري)',
                          hintText: 'أدخل اسم الشخص أو اتركه فارغاً',
                          prefixIcon: Icon(AppIcons.contact, color: AppTheme.primaryColor),
                        ),
                        validator: (v) {
                          // إذا تم إدخال رقم هاتف، يجب إدخال اسم
                          if (_contactPhoneCtrl.text.trim().isNotEmpty && 
                              (v == null || v.trim().isEmpty)) {
                            return 'أدخل اسم جهة الاتصال عند إدخال رقم الهاتف';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // رقم الهاتف (اختياري)
                      TextFormField(
                        controller: _contactPhoneCtrl,
                        decoration: InputDecoration(
                          labelText: 'رقم الهاتف (اختياري)',
                          hintText: 'أدخل رقم الهاتف',
                          prefixIcon: Icon(Icons.phone, color: AppTheme.primaryColor),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          // إذا تم إدخال اسم، يمكن إدخال رقم هاتف أو تركه فارغاً
                          // إذا تم إدخال رقم هاتف، يجب إدخال اسم
                          if (v != null && v.trim().isNotEmpty && 
                              _contactNameCtrl.text.trim().isEmpty) {
                            return 'أدخل اسم جهة الاتصال أولاً';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // المبلغ
                      TextFormField(
                        controller: _amountCtrl,
                        decoration: InputDecoration(
                          labelText: 'المبلغ',
                          hintText: 'أدخل المبلغ',
                          prefixIcon: Icon(Icons.attach_money, color: AppTheme.primaryColor),
                          suffixText: 'ج.س',
                        ),
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => (double.tryParse(v ?? '') == null) ? 'أدخل مبلغ صحيح' : null,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // الوصف
                      TextFormField(
                        controller: _descriptionCtrl,
                        decoration: InputDecoration(
                          labelText: 'الوصف (اختياري)',
                          hintText: 'أدخل وصف للدين',
                          prefixIcon: Icon(Icons.description, color: AppTheme.primaryColor),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // أزرار الحفظ والإلغاء
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: AppTheme.textSecondary),
                      ),
                      child: Text(
                        'إلغاء',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveDebt,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppTheme.primaryColor,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(AppIcons.save, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'حفظ الدين',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveDebt() async {
    if (!_form.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final repo = DebtRepo(ref.read(dbProvider));
      
      int contactId;
      final contactName = _contactNameCtrl.text.trim();
      
      if (contactName.isNotEmpty) {
        // إنشاء جهة اتصال جديدة
        final contactPhone = _contactPhoneCtrl.text.trim().isEmpty 
            ? null 
            : _contactPhoneCtrl.text.trim();
        
        contactId = await repo.addContact(
          contactName,
          phone: contactPhone,
        );
      } else {
        // إنشاء جهة اتصال افتراضية للديون بدون جهة اتصال محددة
        contactId = await repo.addContact('غير محدد');
      }
      
      final amount = double.parse(_amountCtrl.text);
      final description = _descriptionCtrl.text.trim().isEmpty 
          ? null 
          : _descriptionCtrl.text.trim();
      
      await repo.addDebt(
        contactId: contactId,
        amount: amount,
        type: _type,
        description: description,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('تم حفظ الدين بنجاح'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true); // إرجاع true للإشارة لنجاح العملية
      }
    } catch (e, stackTrace) {
      print('خطأ في حفظ الدين: $e');
      print('Stack trace: $stackTrace');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ في حفظ الدين: $e'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _amountCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }
}
