import '../../../../core/errors/failure.dart';
import '../entities/category_entity.dart';

// عقد المستودع في طبقة Domain لتوحيد عمليات الأقسام والمزامنة والحذف المزدوج
abstract class CategoryRepository {
  // جلب الأقسام (محلياً أولاً مع المزامنة عند توفر الاتصال)
  Future<({List<CategoryEntity>? categories, Failure? failure})> getCategories();

  // إضافة قسم جديد محلياً أولاً ثم مزامنته
  Future<({CategoryEntity? category, Failure? failure})> createCategory({
    required String name,
    String? description,
  });

  // تعديل قسم محلياً أولاً ثم مزامنته
  Future<({bool success, Failure? failure})> updateCategory({
    required int id,
    required String name,
    String? description,
  });

  // حذف نهائي (محلياً وعلى السيرفر)
  Future<({bool success, Failure? failure})> deleteCategory(int id);

  // إزالة القسم من الهاتف فقط دون حذفه من السيرفر
  Future<({bool success, Failure? failure})> removeFromDeviceOnly(int id);

  // تشغيل المزامنة ثنائية المراحل (Push Pending ثم Pull & Merge)
  Future<({bool success, Failure? failure})> syncCategories();
}