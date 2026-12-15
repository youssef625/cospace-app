import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_constants.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/services/location_service.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/categories/model/category_model.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_cubit.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_state.dart';
import 'package:cospace_vendor/features/categories/widgets/add_category_dialog.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_cubit.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_gps_location_field.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_image_picker_widget.dart';
import 'package:cospace_vendor/shared/custom_button.dart';
import 'package:cospace_vendor/shared/custom_text_field.dart';

class AddVenueScreen extends StatefulWidget {
  final VenueModel? venueToEdit;

  const AddVenueScreen({super.key, this.venueToEdit});

  @override
  State<AddVenueScreen> createState() => _AddVenueScreenState();
}

class _AddVenueScreenState extends State<AddVenueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategoryId;
  String? _pendingCategoryId;
  String? _imagePath;
  int _roomsCount = 1;
  int _seatsPerRoom = AppConstants.maxSeatsPerRoom;
  double? _latitude;
  double? _longitude;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.venueToEdit != null) {
      final v = widget.venueToEdit!;
      _nameController.text = v.name;
      _descriptionController.text = v.description;
      _selectedCategoryId = v.categoryId;
      _imagePath = v.imageUrl;
      _roomsCount = v.roomsCount;
      _seatsPerRoom = v.seatsPerRoom;
      _latitude = v.lat;
      _longitude = v.lng;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _openAddCategory(BuildContext context) {
    AddCategoryDialog.show(
      context,
      onAdd: (name) async {
        final newId = await context.read<CategoriesCubit>().addCategory(name);
        if (newId != null && mounted) {
          setState(() {
            _selectedCategoryId = newId;
            _pendingCategoryId = newId;
          });
        }
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      context.showSnackBar(context.l10n.pleaseSelectCategory, isError: true);
      return;
    }

    if (_imagePath == null || _imagePath!.trim().isEmpty) {
      context.showSnackBar(context.l10n.pleaseSelectImage, isError: true);
      return;
    }

    if (_latitude == null || _longitude == null) {
      context.showSnackBar(context.l10n.pleaseCaptureGps, isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    if (widget.venueToEdit != null) {
      try {
        await context.read<VenuesCubit>().updateVenue(
              oldVenue: widget.venueToEdit!,
              newName: _nameController.text.trim(),
              newDescription: _descriptionController.text.trim(),
              newCategoryId: _selectedCategoryId,
              newImageUrl: _imagePath,
              newRoomsCount: _roomsCount,
              newSeatsPerRoom: _seatsPerRoom,
              newLat: _latitude,
              newLng: _longitude,
            );
        if (mounted) {
          Navigator.of(context).pop();
          context.showSnackBar(context.l10n.venueUpdatedSuccess);
        }
      } catch (e) {
        if (mounted) {
          context.showSnackBar(e.toString(), isError: true);
        }
      } finally {
        if (mounted) {
          setState(() => _isSubmitting = false);
        }
      }
      return;
    }

    final newVenue = VenueModel(
      id: '',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      categoryId: _selectedCategoryId!,
      imageUrl: _imagePath!,
      roomsCount: _roomsCount,
      seatsPerRoom: _seatsPerRoom,
      lat: _latitude!,
      lng: _longitude!,
    );

    try {
      await context.read<VenuesCubit>().addVenue(newVenue);
      if (mounted) {
        Navigator.of(context).pop();
        context.showSnackBar(context.l10n.venueAddedSuccess);
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar(e.toString(), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.venueToEdit != null
              ? context.l10n.editVenue
              : context.l10n.registerVenue,
          style: TextStyle(
            fontSize: AppFonts.heading2,
            fontWeight: AppFonts.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSizes.p16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VenueImagePickerWidget(
                initialImagePath: _imagePath,
                onImageSelected: (path) => _imagePath = path,
              ),
              SizedBox(height: AppSizes.v16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.selectCategory,
                    style: TextStyle(
                      fontSize: AppFonts.bodyMedium,
                      fontWeight: AppFonts.semiBold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openAddCategory(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      context.l10n.addCategory,
                      style: TextStyle(fontSize: AppFonts.bodySmall),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSizes.v4),
              BlocBuilder<CategoriesCubit, CategoriesState>(
                builder: (context, state) {
                  List<CategoryModel> categories = [];
                  if (state is CategoriesLoaded) {
                    categories = state.categories;
                  }

                  if (categories.isEmpty && state is! CategoriesLoading) {
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(AppSizes.p12),
                      decoration: BoxDecoration(
                        color: context.colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        border: Border.all(color: context.colorScheme.outline),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n.noCategoriesYet,
                              style: TextStyle(
                                fontSize: AppFonts.bodySmall,
                                color: context.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () => _openAddCategory(context),
                            child: Text(context.l10n.addCategory),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_pendingCategoryId != null &&
                      categories.any((c) => c.id == _pendingCategoryId)) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() => _pendingCategoryId = null);
                      }
                    });
                  }

                  final hasPending = _pendingCategoryId != null &&
                      _selectedCategoryId == _pendingCategoryId;
                  final selectedValue =
                      categories.any((c) => c.id == _selectedCategoryId)
                          ? _selectedCategoryId
                          : (hasPending
                              ? null
                              : (categories.isNotEmpty
                                  ? categories.first.id
                                  : null));

                  if (!hasPending &&
                      _selectedCategoryId != selectedValue &&
                      selectedValue != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _selectedCategoryId != selectedValue) {
                        setState(() => _selectedCategoryId = selectedValue);
                      }
                    });
                  }

                  return DropdownButtonFormField<String>(
                    key: ValueKey(selectedValue),
                    initialValue: selectedValue,
                    decoration: InputDecoration(
                      hintText: context.l10n.selectCategoryPlaceholder,
                      filled: true,
                      fillColor: context.colorScheme.surface,
                      contentPadding: EdgeInsetsDirectional.symmetric(
                        horizontal: AppSizes.p16,
                        vertical: AppSizes.v12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        borderSide:
                            BorderSide(color: context.colorScheme.outline),
                      ),
                    ),
                    items: categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat.id,
                        child: Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: AppFonts.bodyMedium,
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedCategoryId = val),
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return context.l10n.pleaseSelectCategory;
                      }
                      return null;
                    },
                  );
                },
              ),
              SizedBox(height: AppSizes.v16),

              Text(
                context.l10n.venueName,
                style: TextStyle(
                  fontSize: AppFonts.bodyMedium,
                  fontWeight: AppFonts.semiBold,
                  color: context.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.v8),
              CustomTextField(
                controller: _nameController,
                hintText: context.l10n.enterVenueName,
                prefixIcon: AppIcons.venues,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return context.l10n.fieldRequired;
                  }
                  return null;
                },
              ),
              SizedBox(height: AppSizes.v16),

              Text(
                context.l10n.venueDescription,
                style: TextStyle(
                  fontSize: AppFonts.bodyMedium,
                  fontWeight: AppFonts.semiBold,
                  color: context.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.v8),
              CustomTextField(
                controller: _descriptionController,
                hintText: context.l10n.enterVenueDescription,
                maxLines: 3,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return context.l10n.fieldRequired;
                  }
                  return null;
                },
              ),
              SizedBox(height: AppSizes.v16),

              Text(
                context.l10n.roomsCount,
                style: TextStyle(
                  fontSize: AppFonts.bodyMedium,
                  fontWeight: AppFonts.semiBold,
                  color: context.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.v8),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p16,
                  vertical: AppSizes.v8,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppSizes.r12),
                  border: Border.all(color: context.colorScheme.outline),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppIcons.room,
                          color: context.colorScheme.primary,
                        ),
                        SizedBox(width: AppSizes.p8),
                        Text(
                          '$_roomsCount',
                          style: TextStyle(
                            fontSize: AppFonts.heading3,
                            fontWeight: AppFonts.bold,
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: _roomsCount > AppConstants.minRoomsCount
                              ? () => setState(() => _roomsCount--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        SizedBox(width: AppSizes.p8),
                        IconButton.filledTonal(
                          onPressed: () => setState(() => _roomsCount++),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.v16),

              Text(
                context.l10n.seatsPerRoom,
                style: TextStyle(
                  fontSize: AppFonts.bodyMedium,
                  fontWeight: AppFonts.semiBold,
                  color: context.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.v8),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p16,
                  vertical: AppSizes.v8,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppSizes.r12),
                  border: Border.all(color: context.colorScheme.outline),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppIcons.seat,
                          color: context.colorScheme.primary,
                        ),
                        SizedBox(width: AppSizes.p8),
                        Text(
                          '$_seatsPerRoom',
                          style: TextStyle(
                            fontSize: AppFonts.heading3,
                            fontWeight: AppFonts.bold,
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: _seatsPerRoom > AppConstants.minSeatsPerRoom
                              ? () => setState(() => _seatsPerRoom--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        SizedBox(width: AppSizes.p8),
                        IconButton.filledTonal(
                          onPressed: _seatsPerRoom < AppConstants.maxSeatsPerRoom
                              ? () => setState(() => _seatsPerRoom++)
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.v12),

              Container(
                padding: EdgeInsets.all(AppSizes.p12),
                decoration: BoxDecoration(
                  color: context.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppSizes.r12),
                  border: Border.all(
                    color: context.colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      AppIcons.time,
                      size: AppSizes.iconSmall,
                      color: context.colorScheme.primary,
                    ),
                    SizedBox(width: AppSizes.p8),
                    Expanded(
                      child: Text(
                        context.l10n.dailyTimeSlotsInfo,
                        style: TextStyle(
                          fontSize: AppFonts.caption,
                          fontWeight: AppFonts.medium,
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.v16),

              VenueGpsLocationField(
                initialCoordinates: _latitude != null && _longitude != null
                    ? GpsCoordinates(
                        latitude: _latitude!,
                        longitude: _longitude!,
                      )
                    : null,
                onLocationCaptured: (lat, lng) {
                  _latitude = lat;
                  _longitude = lng;
                },
              ),
              SizedBox(height: AppSizes.v24),

              CustomButton(
                text: widget.venueToEdit != null
                    ? context.l10n.saveChanges
                    : context.l10n.saveVenue,
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
              SizedBox(height: AppSizes.v32),
            ],
          ),
        ),
      ),
    );
  }
}
