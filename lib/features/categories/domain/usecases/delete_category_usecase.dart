import '../../../../core/errors/failure.dart';
import '../repositories/category_repository.dart';

class DeleteCategoryUseCase {
  DeleteCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  Future<({bool success, Failure? failure})> call(int id) {
    return _repository.deleteCategory(id);
  }
}