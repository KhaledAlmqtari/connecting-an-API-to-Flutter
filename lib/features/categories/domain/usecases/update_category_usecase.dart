import '../../../../core/errors/failure.dart';
import '../repositories/category_repository.dart';

class UpdateCategoryUseCase {
  UpdateCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  Future<({bool success, Failure? failure})> call({
    required int id,
    required String name,
    String? description,
  }) {
    return _repository.updateCategory(
      id: id,
      name: name,
      description: description,
    );
  }
}