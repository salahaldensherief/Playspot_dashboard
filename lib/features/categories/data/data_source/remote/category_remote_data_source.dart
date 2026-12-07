import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/category_model.dart';
import '../../models/city_model.dart';
import '../../models/activity_type_model.dart';

abstract class CategoryRemoteSource {
  Future<List<CategoryModel>> getCategories();
  Future<void> addCategory(CategoryModel category);
  Future<void> updateCategory(CategoryModel category);
  Future<void> deleteCategory(String id);

  // Cities
  Future<List<CityModel>> getCities();
  Future<void> addCity(CityModel city);
  Future<void> updateCity(CityModel city);
  Future<void> deleteCity(String id);

  // Activity Types
  Future<List<ActivityTypeModel>> getActivityTypes();
  Future<ActivityTypeModel> addActivityType(ActivityTypeModel activityType);
  Future<ActivityTypeModel> updateActivityType(ActivityTypeModel activityType);
  Future<void> deleteActivityType(String id);
}

class CategoryRemoteSourceImpl implements CategoryRemoteSource {
  final SupabaseClient _supabase;

  CategoryRemoteSourceImpl(this._supabase);

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _supabase
        .from('categories')
        .select()
        .order('name_en');
    return (response as List)
        .map((json) => CategoryModel.fromJson(json))
        .toList();
  }

  @override
  Future<void> addCategory(CategoryModel category) async {
    await _supabase.from('categories').insert(category.toJson());
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    await _supabase
        .from('categories')
        .update(category.toJson())
        .eq('id', category.id);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _supabase.from('categories').delete().eq('id', id);
  }

  // Cities implementation
  @override
  Future<List<CityModel>> getCities() async {
    final response = await _supabase.from('cities').select().order('name_en');
    return (response as List).map((json) => CityModel.fromJson(json)).toList();
  }

  @override
  Future<void> addCity(CityModel city) async {
    await _supabase.from('cities').insert(city.toJson());
  }

  @override
  Future<void> updateCity(CityModel city) async {
    await _supabase.from('cities').update(city.toJson()).eq('id', city.id);
  }

  @override
  Future<void> deleteCity(String id) async {
    await _supabase.from('cities').delete().eq('id', id);
  }

  // Activity Types Implementation
  @override
  Future<List<ActivityTypeModel>> getActivityTypes() async {
    final response = await _supabase
        .from('activity_types')
        .select()
        .order('sort_order');
    return (response as List)
        .map((json) => ActivityTypeModel.fromJson(json))
        .toList();
  }

  @override
  Future<ActivityTypeModel> addActivityType(
    ActivityTypeModel activityType,
  ) async {
    if (activityType.loungeId != null) return _saveOwnerActivity(activityType);
    final response = await _supabase
        .from('activity_types')
        .insert(activityType.toJson())
        .select()
        .single();
    return ActivityTypeModel.fromJson(response);
  }

  @override
  Future<ActivityTypeModel> updateActivityType(
    ActivityTypeModel activityType,
  ) async {
    if (activityType.loungeId != null) return _saveOwnerActivity(activityType);
    final response = await _supabase
        .from('activity_types')
        .update(activityType.toJson())
        .eq('id', activityType.id)
        .select()
        .single();
    return ActivityTypeModel.fromJson(response);
  }

  @override
  Future<void> deleteActivityType(String id) async {
    await _supabase.from('activity_types').delete().eq('id', id);
  }

  Future<ActivityTypeModel> _saveOwnerActivity(
    ActivityTypeModel activity,
  ) async {
    final response = await _supabase.rpc(
      'save_owner_room_activity',
      params: {
        'p_lounge_id': activity.loungeId,
        'p_activity': activity.toJson(),
      },
    );
    final saved = ActivityTypeModel.fromJson(
      Map<String, dynamic>.from(response),
    );
    if (saved.id.isEmpty || saved.loungeId != activity.loungeId) {
      throw const FormatException('Unconfirmed owner activity');
    }
    return saved;
  }
}
