import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../models/category_model.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/category_provider.dart';

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({super.key});

  static const String routeName = '/add-category';

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  late TransactionType _selectedType;
  late String _selectedIcon;
  late int _selectedColor;
  bool _isEditMode = false;
  CategoryModel? _existingCategory;
  bool _initialized = false;

  // ---------------------------------------------------------------------------
  // Available icons for the picker
  // ---------------------------------------------------------------------------
  static const List<MapEntry<String, IconData>> _availableIcons = [
    MapEntry('restaurant', Icons.restaurant),
    MapEntry('directions_car', Icons.directions_car),
    MapEntry('home', Icons.home),
    MapEntry('receipt_long', Icons.receipt_long),
    MapEntry('local_hospital', Icons.local_hospital),
    MapEntry('school', Icons.school),
    MapEntry('movie', Icons.movie),
    MapEntry('checkroom', Icons.checkroom),
    MapEntry('devices', Icons.devices),
    MapEntry('pets', Icons.pets),
    MapEntry('card_giftcard', Icons.card_giftcard),
    MapEntry('work', Icons.work),
    MapEntry('laptop', Icons.laptop),
    MapEntry('trending_up', Icons.trending_up),
    MapEntry('storefront', Icons.storefront),
    MapEntry('replay', Icons.replay),
    MapEntry('shopping_cart', Icons.shopping_cart),
    MapEntry('flight', Icons.flight),
    MapEntry('fitness_center', Icons.fitness_center),
    MapEntry('savings', Icons.savings),
    MapEntry('account_balance', Icons.account_balance),
    MapEntry('attach_money', Icons.attach_money),
    MapEntry('more_horiz', Icons.more_horiz),
    MapEntry('local_cafe', Icons.local_cafe),
    MapEntry('local_grocery_store', Icons.local_grocery_store),
    MapEntry('music_note', Icons.music_note),
    MapEntry('sports_esports', Icons.sports_esports),
    MapEntry('child_care', Icons.child_care),
    MapEntry('build', Icons.build),
    MapEntry('wifi', Icons.wifi),
  ];

  // ---------------------------------------------------------------------------
  // Available colors for the picker
  // ---------------------------------------------------------------------------
  static const List<int> _availableColors = [
    0xFFE53935, // Red
    0xFFD81B60, // Pink
    0xFF8E24AA, // Purple
    0xFF5C6BC0, // Indigo
    0xFF1E88E5, // Blue
    0xFF039BE5, // Light Blue
    0xFF00ACC1, // Cyan
    0xFF00897B, // Teal
    0xFF43A047, // Green
    0xFF7CB342, // Light Green
    0xFFFDD835, // Yellow
    0xFFFB8C00, // Orange
    0xFFFF7043, // Deep Orange
    0xFF8D6E63, // Brown
    0xFF78909C, // Blue Grey
    0xFFAB47BC, // Medium Purple
    0xFF26A69A, // Medium Teal
    0xFFEF5350, // Light Red
    0xFF42A5F5, // Medium Blue
    0xFF66BB6A, // Medium Green
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is CategoryModel) {
        _isEditMode = true;
        _existingCategory = args;
        _nameController.text = args.name;
        _selectedType = args.type;
        _selectedIcon = args.icon;
        _selectedColor = int.tryParse(args.color) ?? _availableColors.first;
      } else {
        _selectedType = TransactionType.expense;
        _selectedIcon = _availableIcons.first.key;
        _selectedColor = _availableColors.first;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Editar categoria' : 'Nueva categoria'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          children: [
            // ----- Preview -----
            _buildPreview(theme),
            const SizedBox(height: 24),

            // ----- Name field -----
            Text(
              'Nombre',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              validator: Validators.categoryName,
              textCapitalization: TextCapitalization.sentences,
              maxLength: AppConstants.maxCategoryNameLength,
              decoration: const InputDecoration(
                hintText: 'Ej: Alimentacion',
                counterText: '',
                prefixIcon: Icon(Icons.label_outline),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // ----- Type selector -----
            Text(
              'Tipo',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _buildTypeSelector(theme),
            const SizedBox(height: 24),

            // ----- Icon picker -----
            Text(
              'Icono',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _buildIconPicker(theme),
            const SizedBox(height: 24),

            // ----- Color picker -----
            Text(
              'Color',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _buildColorPicker(theme),
            const SizedBox(height: 32),

            // ----- Save button -----
            SizedBox(
              height: 52,
              child: Consumer<CategoryProvider>(
                builder: (context, provider, _) {
                  return ElevatedButton(
                    onPressed: provider.isLoading ? null : _save,
                    child: provider.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditMode ? 'Guardar cambios' : 'Crear categoria',
                          ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Preview
  // ---------------------------------------------------------------------------
  Widget _buildPreview(ThemeData theme) {
    final color = Color(_selectedColor);
    final iconData = AppConstants.categoryIcons[_selectedIcon] ??
        _availableIcons
            .firstWhere(
              (e) => e.key == _selectedIcon,
              orElse: () => _availableIcons.first,
            )
            .value;
    final name =
        _nameController.text.trim().isEmpty ? 'Nombre' : _nameController.text;

    return Center(
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          border: Border.all(
            color: theme.dividerTheme.color ?? theme.dividerColor,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: color, size: 28),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                name,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Type selector
  // ---------------------------------------------------------------------------
  Widget _buildTypeSelector(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _TypeChip(
            label: 'Gasto',
            icon: Icons.arrow_downward,
            selected: _selectedType == TransactionType.expense,
            color: theme.colorScheme.error,
            onTap: () => setState(() => _selectedType = TransactionType.expense),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TypeChip(
            label: 'Ingreso',
            icon: Icons.arrow_upward,
            selected: _selectedType == TransactionType.income,
            color: AppTheme.successColor,
            onTap: () => setState(() => _selectedType = TransactionType.income),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Icon picker
  // ---------------------------------------------------------------------------
  Widget _buildIconPicker(ThemeData theme) {
    final color = Color(_selectedColor);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: theme.dividerTheme.color ?? theme.dividerColor,
        ),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: _availableIcons.length,
        itemBuilder: (context, index) {
          final entry = _availableIcons[index];
          final isSelected = _selectedIcon == entry.key;

          return GestureDetector(
            onTap: () => setState(() => _selectedIcon = entry.key),
            child: AnimatedContainer(
              duration: AppConstants.shortAnimation,
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Icon(
                entry.value,
                size: 22,
                color: isSelected
                    ? color
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Color picker
  // ---------------------------------------------------------------------------
  Widget _buildColorPicker(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: theme.dividerTheme.color ?? theme.dividerColor,
        ),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: _availableColors.length,
        itemBuilder: (context, index) {
          final colorValue = _availableColors[index];
          final isSelected = _selectedColor == colorValue;

          return GestureDetector(
            onTap: () => setState(() => _selectedColor = colorValue),
            child: AnimatedContainer(
              duration: AppConstants.shortAnimation,
              decoration: BoxDecoration(
                color: Color(colorValue),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.transparent,
                  width: 3,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Color(colorValue).withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Save
  // ---------------------------------------------------------------------------
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final userId = authProvider.userId;

    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: usuario no autenticado')),
        );
      }
      return;
    }

    final category = CategoryModel(
      id: _existingCategory?.id ?? const Uuid().v4(),
      userId: userId,
      name: _nameController.text.trim(),
      icon: _selectedIcon,
      color: _selectedColor.toString(),
      isDefault: _existingCategory?.isDefault ?? false,
      type: _selectedType,
    );

    if (_isEditMode) {
      await categoryProvider.updateCategory(category);
    } else {
      await categoryProvider.addCategory(category);
    }

    if (mounted) {
      if (categoryProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${categoryProvider.error}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode ? 'Categoria actualizada' : 'Categoria creada',
            ),
          ),
        );
        Navigator.pop(context);
      }
    }
  }
}

// =============================================================================
// Type selector chip
// =============================================================================
class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.shortAnimation,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(
            color: selected
                ? color
                : theme.dividerTheme.color ?? theme.dividerColor,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? color : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? color : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
