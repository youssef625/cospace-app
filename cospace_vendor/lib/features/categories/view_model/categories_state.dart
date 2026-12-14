import 'package:equatable/equatable.dart';
import 'package:cospace_vendor/features/categories/model/category_model.dart';

sealed class CategoriesState extends Equatable {
  const CategoriesState();

  @override
  List<Object?> get props => [];
}

final class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesLoaded extends CategoriesState {
  final List<CategoryModel> categories;
  final String? successMessage;

  const CategoriesLoaded(this.categories, {this.successMessage});

  @override
  List<Object?> get props => [categories, successMessage];
}

final class CategoriesError extends CategoriesState {
  final String message;

  const CategoriesError(this.message);

  @override
  List<Object?> get props => [message];
}
