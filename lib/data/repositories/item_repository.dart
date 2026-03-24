import '../entities/item_entity.dart';
import '../../objectbox.g.dart';

class ItemRepository {
  final Box<ItemEntity> _box;

  ItemRepository(this._box);

  List<ItemEntity> getAll() => _box.getAll();

  ItemEntity? getById(int id) => _box.get(id);

  void add(ItemEntity item) => _box.put(item);

  void update(ItemEntity item) => _box.put(item);

  void delete(int id) => _box.remove(id);

  List<ItemEntity> searchByName(String query) {
    return _box.query(ItemEntity_.name.contains(query, caseSensitive: false))
        .build()
        .find();
  }

  List<ItemEntity> filterByCategory(int categoryId) {
    return _box.query(ItemEntity_.categoryId.equals(categoryId)).build().find();
  }
}