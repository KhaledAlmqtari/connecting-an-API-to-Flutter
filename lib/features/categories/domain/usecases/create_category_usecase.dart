import '../../../../core/errors/failure.dart';
import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class CreateCategoryUseCase {
  CreateCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  Future<({CategoryEntity? category, Failure? failure})> call({
    required String name,
    String? description,
  }) {
    return _repository.createCategory(name: name, description: description);
  }
}