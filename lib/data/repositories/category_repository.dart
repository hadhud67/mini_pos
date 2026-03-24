import '../entities/category_entity.dart';
import '../../objectbox.g.dart';

class CategoryRepository {
  final Box<CategoryEntity> _box;

  CategoryRepository(this._box);

  List<CategoryEntity> getAll() => _box.getAll();

  void add(CategoryEntity category) => _box.put(category);

  void delete(int id) => _box.remove(id);

  CategoryEntity? getById(int id) => _box.get(id);

  void update(CategoryEntity category) => _box.put(category);
}