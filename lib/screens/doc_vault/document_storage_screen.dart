import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:innotegy/widgets/app_sidebar.dart';
import 'package:url_launcher/url_launcher.dart';

class CertificationVaultScreen
    extends
        StatefulWidget {
  const CertificationVaultScreen({
    super.key,
  });

  @override
  State<
    CertificationVaultScreen
  >
  createState() => _CertificationVaultScreenState();
}

class _CertificationVaultScreenState
    extends
        State<
          CertificationVaultScreen
        > {
  static const List<
    String
  >
  _certificationCategories = [
    'GlobalG.A.P.',
    'HACCP / Food Safety',
    'Organic',
    'Water Stewardship',
    'Soil & Input Audits',
  ];

  String _selectedCategory = 'ALL';
  String _searchQuery = '';

  Future<
    void
  >
  _openUploadDialog() async {
    await showDialog<
      void
    >(
      context: context,
      builder:
          (
            context,
          ) => _UploadCertificationDocDialog(
            categories: _certificationCategories,
          ),
    );
  }

  Future<
    void
  >
  _openDocumentUrl(
    String url,
  ) async {
    final uri = Uri.tryParse(
      url,
    );
    if (uri ==
        null)
      return;
    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    )) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(
            'Could not open document link.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final double screenWidth = MediaQuery.of(
      context,
    ).size.width;
    final bool isDesktop =
        screenWidth >=
        1024;

    return Scaffold(
      backgroundColor: const Color(
        0xFFF8F9FA,
      ),
      drawer: isDesktop
          ? null
          : const AppSidebarDrawer(
              activeRoute: 'Certification Vault',
            ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(
          color: Colors.black87,
        ),
        title: const Text(
          'Certification Document Vault',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 14,
            ),
            child: ElevatedButton.icon(
              onPressed: _openUploadDialog,
              icon: const Icon(
                Icons.upload_file_outlined,
                size: 16,
              ),
              label: const Text(
                'Upload Doc',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(
                  0xFF1CB026,
                ),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    8,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            const SizedBox(
              width: 240,
              child: AppSidebarContent(
                activeRoute: 'Certification Vault',
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder:
                  (
                    context,
                    constraints,
                  ) {
                    final bool isMobile =
                        constraints.maxWidth <
                        700;

                    return SingleChildScrollView(
                      padding: EdgeInsets.all(
                        isMobile
                            ? 12
                            : 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _VaultKpiRow(
                            categories: _certificationCategories,
                            crossAxisCount: isMobile
                                ? 2
                                : 4,
                            isCompact: isMobile,
                            onSelectCategory:
                                (
                                  cat,
                                ) {
                                  setState(
                                    () => _selectedCategory = cat,
                                  );
                                },
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          _CategoryFilterAndSearchCard(
                            categories: _certificationCategories,
                            selectedCategory: _selectedCategory,
                            searchQuery: _searchQuery,
                            onCategorySelected:
                                (
                                  cat,
                                ) {
                                  setState(
                                    () => _selectedCategory = cat,
                                  );
                                },
                            onSearchChanged:
                                (
                                  q,
                                ) {
                                  setState(
                                    () => _searchQuery = q.trim().toLowerCase(),
                                  );
                                },
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          _VaultDocumentsSection(
                            isMobile: isMobile,
                            selectedCategory: _selectedCategory,
                            searchQuery: _searchQuery,
                            onOpenDocument: _openDocumentUrl,
                            onUploadTap: _openUploadDialog,
                          ),
                        ],
                      ),
                    );
                  },
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultKpiRow
    extends
        StatelessWidget {
  final List<
    String
  >
  categories;
  final int crossAxisCount;
  final bool isCompact;
  final ValueChanged<
    String
  >
  onSelectCategory;

  const _VaultKpiRow({
    required this.categories,
    required this.crossAxisCount,
    required this.isCompact,
    required this.onSelectCategory,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return StreamBuilder<
      QuerySnapshot
    >(
      stream: FirebaseFirestore.instance
          .collection(
            'certificationDocuments',
          )
          .snapshots(),
      builder:
          (
            context,
            snapshot,
          ) {
            final docs =
                snapshot.data?.docs ??
                [];
            final maps = docs
                .map(
                  (
                    d,
                  ) =>
                      d.data()
                          as Map<
                            String,
                            dynamic
                          >?,
                )
                .whereType()
                .toList();

            final totalDocs = maps.length;
            final globalGapCount = maps.where(
              (
                data,
              ) {
                final cat =
                    (data['certificationCategory'] ??
                            '')
                        .toString();
                return cat ==
                    'GlobalG.A.P.';
              },
            ).length;

            final now = DateTime.now();
            final expiringSoonCount = maps.where(
              (
                data,
              ) {
                final exp = data['expiryDate'];
                if (exp
                    is Timestamp) {
                  final daysLeft = exp
                      .toDate()
                      .difference(
                        now,
                      )
                      .inDays;
                  return daysLeft >=
                          0 &&
                      daysLeft <=
                          30;
                }
                return false;
              },
            ).length;

            final activeCategoriesCount = maps
                .map(
                  (
                    data,
                  ) =>
                      (data['certificationCategory'] ??
                              '')
                          .toString(),
                )
                .where(
                  (
                    c,
                  ) => c.isNotEmpty,
                )
                .toSet()
                .length;

            final cards = [
              (
                'Total Vault Docs',
                '$totalDocs',
                Icons.folder_copy_outlined,
                Colors.blueGrey,
                'ALL',
              ),
              (
                'GlobalG.A.P. Files',
                '$globalGapCount',
                Icons.verified_outlined,
                const Color(
                  0xFF1CB026,
                ),
                'GlobalG.A.P.',
              ),
              (
                'Expiring (30d)',
                '$expiringSoonCount',
                Icons.event_busy_outlined,
                Colors.orange,
                'ALL',
              ),
              (
                'Active Standards',
                '$activeCategoriesCount',
                Icons.category_outlined,
                Colors.teal,
                'ALL',
              ),
            ];

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: isCompact
                    ? 86
                    : 94,
              ),
              itemBuilder:
                  (
                    context,
                    index,
                  ) {
                    final item = cards[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(
                        12,
                      ),
                      onTap: () => onSelectCategory(
                        item.$5,
                      ),
                      child: Container(
                        padding: EdgeInsets.all(
                          isCompact
                              ? 10
                              : 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            12,
                          ),
                          border: Border.all(
                            color: const Color(
                              0xFFEFEFEF,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.$1,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(
                                  item.$3,
                                  size: 16,
                                  color: item.$4,
                                ),
                              ],
                            ),
                            Text(
                              item.$2,
                              style: TextStyle(
                                fontSize: isCompact
                                    ? 18
                                    : 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
            );
          },
    );
  }
}

class _CategoryFilterAndSearchCard
    extends
        StatelessWidget {
  final List<
    String
  >
  categories;
  final String selectedCategory;
  final String searchQuery;
  final ValueChanged<
    String
  >
  onCategorySelected;
  final ValueChanged<
    String
  >
  onSearchChanged;

  const _CategoryFilterAndSearchCard({
    required this.categories,
    required this.selectedCategory,
    required this.searchQuery,
    required this.onCategorySelected,
    required this.onSearchChanged,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final allFilters = [
      'ALL',
      ...categories,
    ];

    return Container(
      padding: const EdgeInsets.all(
        14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          12,
        ),
        border: Border.all(
          color: const Color(
            0xFFEFEFEF,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Search by document title, farm, or file name...',
              hintStyle: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 18,
                color: Colors.grey,
              ),
              filled: true,
              fillColor: const Color(
                0xFFF8F9FA,
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  8,
                ),
                borderSide: const BorderSide(
                  color: Color(
                    0xFFEFEFEF,
                  ),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  8,
                ),
                borderSide: const BorderSide(
                  color: Color(
                    0xFFEFEFEF,
                  ),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  8,
                ),
                borderSide: const BorderSide(
                  color: Color(
                    0xFF1CB026,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 12,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: allFilters.map(
              (
                category,
              ) {
                final bool isSelected =
                    selectedCategory ==
                    category;
                final String label =
                    category ==
                        'ALL'
                    ? 'All Certifications'
                    : category;

                return ChoiceChip(
                  label: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(
                    0xFF1CB026,
                  ),
                  backgroundColor: const Color(
                    0xFFF8F9FA,
                  ),
                  side: BorderSide(
                    color: isSelected
                        ? const Color(
                            0xFF1CB026,
                          )
                        : const Color(
                            0xFFEFEFEF,
                          ),
                  ),
                  onSelected:
                      (
                        _,
                      ) => onCategorySelected(
                        category,
                      ),
                );
              },
            ).toList(),
          ),
        ],
      ),
    );
  }
}

class _VaultDocumentsSection
    extends
        StatelessWidget {
  final bool isMobile;
  final String selectedCategory;
  final String searchQuery;
  final ValueChanged<
    String
  >
  onOpenDocument;
  final VoidCallback onUploadTap;

  const _VaultDocumentsSection({
    required this.isMobile,
    required this.selectedCategory,
    required this.searchQuery,
    required this.onOpenDocument,
    required this.onUploadTap,
  });

  String _formatDate(
    dynamic ts,
  ) {
    if (ts
        is Timestamp) {
      final dt = ts.toDate();
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }
    return '—';
  }

  String _formatSize(
    dynamic bytes,
  ) {
    if (bytes
            is num &&
        bytes >
            0) {
      final kb =
          bytes /
          1024;
      if (kb <
          1024)
        return '${kb.toStringAsFixed(1)} KB';
      return '${(kb / 1024).toStringAsFixed(2)} MB';
    }
    return '—';
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return StreamBuilder<
      QuerySnapshot
    >(
      stream: FirebaseFirestore.instance
          .collection(
            'certificationDocuments',
          )
          .orderBy(
            'uploadedAt',
            descending: true,
          )
          .snapshots(),
      builder:
          (
            context,
            snapshot,
          ) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return Container(
                padding: const EdgeInsets.all(
                  24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    12,
                  ),
                  border: Border.all(
                    color: const Color(
                      0xFFEFEFEF,
                    ),
                  ),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Color(
                      0xFF1CB026,
                    ),
                  ),
                ),
              );
            }

            final rawDocs =
                snapshot.data?.docs ??
                [];
            final docs = rawDocs
                .map(
                  (
                    doc,
                  ) =>
                      doc.data()
                          as Map<
                            String,
                            dynamic
                          >?,
                )
                .whereType()
                .where(
                  (
                    data,
                  ) {
                    final category =
                        (data['certificationCategory'] ??
                                '')
                            .toString();
                    final title =
                        (data['title'] ??
                                '')
                            .toString()
                            .toLowerCase();
                    final farmName =
                        (data['farmName'] ??
                                '')
                            .toString()
                            .toLowerCase();
                    final fileName =
                        (data['fileName'] ??
                                '')
                            .toString()
                            .toLowerCase();

                    final matchesCategory =
                        selectedCategory ==
                            'ALL' ||
                        category ==
                            selectedCategory;
                    final matchesSearch =
                        searchQuery.isEmpty ||
                        title.contains(
                          searchQuery,
                        ) ||
                        farmName.contains(
                          searchQuery,
                        ) ||
                        fileName.contains(
                          searchQuery,
                        ) ||
                        category.toLowerCase().contains(
                          searchQuery,
                        );

                    return matchesCategory &&
                        matchesSearch;
                  },
                )
                .toList();

            if (docs.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(
                  24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    12,
                  ),
                  border: Border.all(
                    color: const Color(
                      0xFFEFEFEF,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.folder_open_outlined,
                      size: 32,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(
                      'No certification documents match your current filter.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    TextButton.icon(
                      onPressed: onUploadTap,
                      icon: const Icon(
                        Icons.add,
                        size: 16,
                        color: Color(
                          0xFF1CB026,
                        ),
                      ),
                      label: const Text(
                        'Upload Certification Document',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(
                            0xFF1CB026,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              separatorBuilder:
                  (
                    _,
                    __,
                  ) => const SizedBox(
                    height: 12,
                  ),
              itemBuilder:
                  (
                    context,
                    index,
                  ) {
                    final data = docs[index];
                    final title =
                        (data['title'] ??
                                'Untitled Document')
                            .toString();
                    final category =
                        (data['certificationCategory'] ??
                                'Uncategorized')
                            .toString();
                    final farmName =
                        (data['farmName'] ??
                                'All Farms')
                            .toString();
                    final fileName =
                        (data['fileName'] ??
                                '')
                            .toString();
                    final uploadedBy =
                        (data['uploadedByName'] ??
                                'Member')
                            .toString();
                    final downloadUrl =
                        (data['downloadUrl'] ??
                                '')
                            .toString();

                    return Container(
                      padding: const EdgeInsets.all(
                        14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          12,
                        ),
                        border: Border.all(
                          color: const Color(
                            0xFFEFEFEF,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.description_outlined,
                                      size: 16,
                                      color: Color(
                                        0xFF1CB026,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 6,
                                    ),
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      const Color(
                                        0xFF1CB026,
                                      ).withOpacity(
                                        0.1,
                                      ),
                                  borderRadius: BorderRadius.circular(
                                    6,
                                  ),
                                ),
                                child: Text(
                                  category,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(
                                      0xFF1CB026,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 4,
                          ),
                          Text(
                            'File: $fileName (${_formatSize(data['fileSizeBytes'])})  •  Farm: $farmName',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Divider(
                            height: 14,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'UPLOADED BY',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey[500],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                uploadedBy,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 4,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'EXPIRY DATE',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.grey[500],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                _formatDate(
                                  data['expiryDate'],
                                ),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 4,
                          ),
                          Text(
                            'Uploaded: ${_formatDate(data['uploadedAt'])}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(
                            height: 6,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: downloadUrl.isEmpty
                                  ? null
                                  : () => onOpenDocument(
                                      downloadUrl,
                                    ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(
                                  50,
                                  20,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Open Document',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(
                                        0xFF1CB026,
                                      ),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2,
                                  ),
                                  Icon(
                                    Icons.open_in_new,
                                    size: 11,
                                    color: Color(
                                      0xFF1CB026,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
            );
          },
    );
  }
}

class _UploadCertificationDocDialog
    extends
        StatefulWidget {
  final List<
    String
  >
  categories;

  const _UploadCertificationDocDialog({
    required this.categories,
  });

  @override
  State<
    _UploadCertificationDocDialog
  >
  createState() => _UploadCertificationDocDialogState();
}

class _UploadCertificationDocDialogState
    extends
        State<
          _UploadCertificationDocDialog
        > {
  final _titleController = TextEditingController();
  final _farmController = TextEditingController();

  late String _selectedCategory;
  DateTime? _expiryDate;
  PlatformFile? _pickedFile;
  bool _isUploading = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categories.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _farmController.dispose();
    super.dispose();
  }

  Future<
    void
  >
  _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'png',
        'jpg',
        'jpeg',
        'doc',
        'docx',
      ],
    );
    if (result !=
            null &&
        result.isNotEmpty) {
      setState(
        () {
          _pickedFile = result.first;
          _errorText = null;
          if (_titleController.text.trim().isEmpty) {
            _titleController.text = _pickedFile!.name.replaceAll(
              RegExp(
                r'\.[^.]+$',
              ),
              '',
            );
          }
        },
      );
    }
  }

  Future<
    void
  >
  _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _expiryDate ??
          now.add(
            const Duration(
              days: 365,
            ),
          ),
      firstDate: now.subtract(
        const Duration(
          days: 30,
        ),
      ),
      lastDate: DateTime(
        now.year +
            10,
      ),
    );
    if (picked !=
        null) {
      setState(
        () => _expiryDate = picked,
      );
    }
  }

  Future<
    void
  >
  _uploadDocument() async {
    final title = _titleController.text.trim();
    final Uint8List? bytes = await _pickedFile?.readAsBytes();
    final fileName = _pickedFile?.name;

    if (title.isEmpty ||
        _pickedFile ==
            null ||
        bytes ==
            null ||
        fileName ==
            null) {
      setState(
        () => _errorText = 'Please enter a document title and choose a file.',
      );
      return;
    }

    setState(
      () {
        _isUploading = true;
        _errorText = null;
      },
    );

    try {
      final user = FirebaseAuth.instance.currentUser;
      final safeCategoryFolder = _selectedCategory.replaceAll(
        RegExp(
          r'[^a-zA-Z0-9_-]',
        ),
        '_',
      );
      final storagePath = 'certification_vault/$safeCategoryFolder/${DateTime.now().millisecondsSinceEpoch}_$fileName';

      final storageRef = FirebaseStorage.instance.ref().child(
        storagePath,
      );
      final uploadSnapshot = await storageRef.putData(
        bytes,
      );
      final downloadUrl = await uploadSnapshot.ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection(
            'certificationDocuments',
          )
          .add(
            {
              'title': title,
              'certificationCategory': _selectedCategory,
              'farmName': _farmController.text.trim().isEmpty
                  ? 'General / All Farms'
                  : _farmController.text.trim(),
              'fileName': fileName,
              'fileSizeBytes': await _pickedFile!.readAsBytes(),
              'storagePath': storagePath,
              'downloadUrl': downloadUrl,
              'expiryDate':
                  _expiryDate !=
                      null
                  ? Timestamp.fromDate(
                      _expiryDate!,
                    )
                  : null,
              'uploadedByUid': user?.uid,
              'uploadedByName':
                  user?.displayName ??
                  user?.email ??
                  'Authenticated User',
              'uploadedAt': FieldValue.serverTimestamp(),
            },
          );

      if (!mounted) return;
      Navigator.of(
        context,
      ).pop();
    } catch (
      e
    ) {
      if (!mounted) return;
      setState(
        () {
          _isUploading = false;
          _errorText = 'Upload failed: $e';
          print(
            _errorText,
          );
        },
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return AlertDialog(
      title: const Text(
        'Upload Certification Document',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Document Title',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              DropdownButtonFormField<
                String
              >(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Certification Category',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: widget.categories
                    .map(
                      (
                        cat,
                      ) => DropdownMenuItem(
                        value: cat,
                        child: Text(
                          cat,
                          style: const TextStyle(
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged:
                    (
                      val,
                    ) {
                      if (val !=
                          null)
                        setState(
                          () => _selectedCategory = val,
                        );
                    },
              ),
              const SizedBox(
                height: 12,
              ),
              TextField(
                controller: _farmController,
                decoration: const InputDecoration(
                  labelText: 'Farm / Site Name (Optional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              OutlinedButton.icon(
                onPressed: _pickExpiryDate,
                icon: const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                ),
                label: Text(
                  _expiryDate ==
                          null
                      ? 'Set Certificate Expiry (Optional)'
                      : 'Expires: ${_expiryDate!.year}-${_expiryDate!.month.toString().padLeft(2, '0')}-${_expiryDate!.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(
                  Icons.attach_file,
                  size: 16,
                ),
                label: Text(
                  _pickedFile ==
                          null
                      ? 'Choose File (PDF, Image, DOC)'
                      : _pickedFile!.name,
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_errorText !=
                  null) ...[
                const SizedBox(
                  height: 10,
                ),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading
              ? null
              : () => Navigator.of(
                  context,
                ).pop(),
          child: const Text(
            'Cancel',
          ),
        ),
        ElevatedButton(
          onPressed: _isUploading
              ? null
              : _uploadDocument,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(
              0xFF1CB026,
            ),
            foregroundColor: Colors.white,
          ),
          child: _isUploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Save to Vault',
                ),
        ),
      ],
    );
  }
}
