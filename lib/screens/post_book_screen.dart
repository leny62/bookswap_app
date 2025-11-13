import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../models/book_model.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class PostBookScreen extends StatefulWidget {
  final BookModel? book; // For editing existing book

  const PostBookScreen({super.key, this.book});

  @override
  State<PostBookScreen> createState() => _PostBookScreenState();
}

class _PostBookScreenState extends State<PostBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  
  BookCondition _selectedCondition = BookCondition.used;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.book != null;
    
    if (_isEditing) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author;
      _selectedCondition = widget.book!.condition;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: AppConstants.imageQuality,
      );

      if (image != null) {
        setState(() {
          _imageFile = File(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final bookProvider = context.read<BookProvider>();

    final userId = authProvider.user?.uid;
    final userName = authProvider.userModel?.displayName ?? 'Unknown';

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not authenticated'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    bool success;
    if (_isEditing) {
      final updatedBook = widget.book!.copyWith(
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        condition: _selectedCondition,
      );
      success = await bookProvider.updateBook(
        book: updatedBook,
        newImageFile: _imageFile,
      );
    } else {
      success = await bookProvider.createBook(
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        condition: _selectedCondition,
        imageFile: _imageFile,
        ownerId: userId,
        ownerName: userName,
      );
    }

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? AppConstants.bookUpdatedMessage
                : AppConstants.bookCreatedMessage,
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            bookProvider.errorMessage ?? 'Failed to save book',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Book' : 'Post a Book'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image picker
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.textGray.withValues(alpha: 0.3),
                        width: 2,
                        style: BorderStyle.solid,
                      ),
                      image: _imageFile != null
                          ? DecorationImage(
                              image: FileImage(_imageFile!),
                              fit: BoxFit.cover,
                            )
                          : (_isEditing && 
                             widget.book!.imageUrl != null && 
                             !widget.book!.imageUrl!.startsWith('local://') &&
                             widget.book!.imageUrl!.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(widget.book!.imageUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null),
                    ),
                    child: _imageFile == null &&
                            (!_isEditing || 
                             widget.book!.imageUrl == null ||
                             widget.book!.imageUrl!.startsWith('local://') ||
                             widget.book!.imageUrl!.isEmpty)
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_a_photo,
                                size: 48,
                                color: AppTheme.textGray,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap to add book cover (Optional)',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppTheme.textGray,
                                    ),
                              ),
                            ],
                          )
                        : Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: CircleAvatar(
                                backgroundColor: AppTheme.primaryDark,
                                child: const Icon(
                                  Icons.edit,
                                  color: AppTheme.accentYellow,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                // Title field
                CustomTextField(
                  controller: _titleController,
                  labelText: 'Book Title',
                  hintText: 'Enter book title',
                  maxLength: AppConstants.maxTitleLength,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter book title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Author field
                CustomTextField(
                  controller: _authorController,
                  labelText: 'Author',
                  hintText: 'Enter author name',
                  maxLength: AppConstants.maxAuthorLength,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter author name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Condition label
                Text(
                  'Condition',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                // Condition chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: BookCondition.values.map((condition) {
                    final isSelected = _selectedCondition == condition;
                    return ChoiceChip(
                      label: Text(condition.displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCondition = condition;
                          });
                        }
                      },
                      selectedColor: AppTheme.accentYellow,
                      backgroundColor: AppTheme.secondaryDark,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppTheme.primaryDark
                            : AppTheme.textWhite,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                // Save button
                Consumer<BookProvider>(
                  builder: (context, bookProvider, _) {
                    return CustomButton(
                      text: _isEditing ? 'Update' : 'Post',
                      onPressed: _saveBook,
                      isLoading: bookProvider.isLoading,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
