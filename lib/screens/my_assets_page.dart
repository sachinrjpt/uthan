import 'package:flutter/material.dart';
// For Clipboard
import '../models/asset_model.dart';
import '../services/api_service.dart';
import '../utils/export_helper.dart'; // Import the export helper

class MyAssetsPage extends StatefulWidget {
  const MyAssetsPage({super.key});

  @override
  State<MyAssetsPage> createState() => _MyAssetsPageState();
}

class AssetRequestItem {
  String? selectedAsset;
  String? quantity;

  AssetRequestItem({this.selectedAsset, this.quantity});
}

class _MyAssetsPageState extends State<MyAssetsPage> {
  final Map<String, int> _assetNameToId = {
    'Laptop': 52,
    'Bottle': 51,
    'Mobile': 49,
    'Chair': 48,
    'Table': 47,
  };

  void _showStockWarningDialog(
    List<Map<String, dynamic>> unavailable,
    List<Map<String, dynamic>> partial,
    List<Map<String, dynamic>> available,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Stock Availability Summary'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (available.isNotEmpty) ...[
                  const Text(
                    '✅ Available Items:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  ...available.map((item) {
                    final sn = item['sN'];
                    final qty = item['requested_quantity'];
                    return Text(
                      '- ${item['asset_name']} (Qty: $qty)${sn != null ? " (S/N: $sn)" : ""}',
                    );
                  }),
                  const SizedBox(height: 10),
                ],
                if (partial.isNotEmpty) ...[
                  const Text(
                    '⚠️ Partially Available Items:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  ...partial.map((item) {
                    final sn = item['sN'];
                    final available = item['available'] ?? 0;

                    final requestedRaw = item.containsKey('requested_quantity')
                        ? item['requested_quantity']
                        : null;
                    final requested = requestedRaw != null
                        ? requestedRaw.toString()
                        : '?';

                    // final requested =
                    //     item['requested_quantity']?.toString() ?? '?';
                    return Text(
                      '- ${item['asset_name']} (Available: $available / Requested: $requested)'
                      '${sn != null ? " (S/N: $sn)" : ""}',
                    );
                  }),
                  const SizedBox(height: 10),
                ],
                if (unavailable.isNotEmpty) ...[
                  const Text(
                    '❌ Unavailable Items:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  ...unavailable.map((item) {
                    final sn = item['sN'];
                    final qty = item['requested_quantity'];
                    return Text(
                      '- ${item['asset_name']} (Qty: $qty)${sn != null ? " (S/N: $sn)" : ""}',
                    );
                  }),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Edit'),
            ),
            ElevatedButton(
              onPressed: () async {
                bool success = true;

                final combinedItems = [
                  ...available,
                  ...partial,
                  ...unavailable,
                ];

                final userRemark = _remark ?? '';

                for (var item in combinedItems) {
                  final assetId = item['asset_id'];
                  final requested = item['requested_quantity'] ?? 0;
                  final availableQty = item['available'] ?? 0;
                  final remaining = requested - availableQty;

                  // ✅ 1. Partial Available → Submit 2 Rows
                  if (partial.contains(item)) {
                    if (availableQty > 0) {
                      final result = await _apiService.submitAssetRequest(
                        assetId: assetId,
                        quantity: availableQty,
                        remark: userRemark,
                      );
                      if (!result) success = false;
                    }
                    if (remaining > 0) {
                      final result = await _apiService.submitAssetRequest(
                        assetId: assetId,
                        quantity: remaining,
                        remark: 'Procurement Request',
                      );
                      if (!result) success = false;
                    }
                  }
                  // ✅ 2. Fully Unavailable → 1 Row with requested quantity
                  else if (unavailable.contains(item)) {
                    final result = await _apiService.submitAssetRequest(
                      assetId: assetId,
                      quantity: requested,
                      remark: 'Procurement Request',
                    );
                    if (!result) success = false;
                  }
                  // ✅ 3. Fully Available → 1 Row
                  else if (available.contains(item)) {
                    final result = await _apiService.submitAssetRequest(
                      assetId: assetId,
                      quantity: requested,
                      remark: userRemark,
                    );
                    if (!result) success = false;
                  }
                }

                if (!mounted) return;
                Navigator.of(context).pop(); // ✅ Close dialog

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? '✅ Requests submitted successfully.'
                          : '❌ Some requests failed.',
                    ),
                  ),
                );

                await _fetchAssets(); // ✅ Refresh table

                setState(() {
                  _requestItems = [AssetRequestItem()]; // Clear form
                  _remark = null;
                });
              },
              child: const Text('Procure Request'),
            ),
          ],
        );
      },
    );
  }

  final ApiService _apiService = ApiService();
  List<Asset> _allAssets = [];
  List<Asset> _filteredAndPaginatedAssets = [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _currentPage = 0;
  final int _itemsPerPage = 10;

  // Form Fields for Popup
  final _formKey = GlobalKey<FormState>();

  String? _remark;

  List<AssetRequestItem> _requestItems = [AssetRequestItem()];

  @override
  void initState() {
    super.initState();
    _fetchAssets();
  }

  Future<void> _fetchAssets() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final assets = await _apiService.fetchAssets(); // ✅ Real API call
      setState(() {
        _allAssets = assets;
        _applyFiltersAndPagination();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading assets: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFiltersAndPagination() {
    List<Asset> tempFilteredAssets;
    if (_searchQuery.isEmpty) {
      tempFilteredAssets = _allAssets;
    } else {
      tempFilteredAssets = _allAssets
          .where(
            (asset) =>
                asset.assets.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                asset.status.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                asset.sN.toString().contains(_searchQuery.toLowerCase()) ||
                (asset.remark?.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ??
                    false),
          )
          .toList();
    }

    final startIndex = _currentPage * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(
      0,
      tempFilteredAssets.length,
    );

    setState(() {
      _filteredAndPaginatedAssets = tempFilteredAssets.sublist(
        startIndex,
        endIndex,
      );
    });
  }

  List<List<dynamic>> _prepareExportData() {
    List<List<dynamic>> data = [];
    data.add(['S/N', 'Assets', 'Status', 'Quantity', 'Remark']);
    for (var asset in _allAssets) {
      data.add([
        asset.sN,
        asset.assets,
        asset.status,
        asset.quantity ?? '',
        asset.remark ?? '',
      ]);
    }
    return data;
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'requested':
        color = Colors.orange;
        break;
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Chip(
      label: Text(
        status,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
      backgroundColor: color,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  // ✅ REPLACE with this new function

  void _showNewRequestPopup() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text('New Request'),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    ..._requestItems.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Column(
                        children: [
                          DropdownButtonFormField<String>(
                            value: item.selectedAsset,
                            decoration: const InputDecoration(
                              labelText: 'Select Asset',
                              border: OutlineInputBorder(),
                            ),
                            items: _assetNameToId.keys
                                .map(
                                  (name) => DropdownMenuItem(
                                    value: name,
                                    child: Text(name),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              setState(() {
                                item.selectedAsset = val;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            initialValue: item.quantity,
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (val) {
                              setState(() {
                                item.quantity = val;
                              });
                            },
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  _requestItems.removeAt(index);
                                });
                              },
                              child: const Text(
                                'Remove',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ),
                          const Divider(),
                        ],
                      );
                    }),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _requestItems.add(AssetRequestItem());
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Another'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Remark',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      onChanged: (val) => _remark = val,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  onPressed: () async {
                    bool allValid = _requestItems.every(
                      (item) =>
                          item.selectedAsset != null &&
                          (int.tryParse(item.quantity ?? '') ?? 0) > 0,
                    );

                    if (!allValid) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all asset details'),
                        ),
                      );
                      return;
                    }

                    final List<Map<String, dynamic>> assetsToCheck =
                        _requestItems.map((item) {
                          final quantity = int.parse(item.quantity!);
                          return {
                            'asset_id': _assetNameToId[item.selectedAsset!]!,
                            'quantity': quantity,
                            'requested_quantity': quantity, // ✅ ADD this
                            'asset_name': item.selectedAsset!, // ✅ ADD this
                          };
                        }).toList();

                    try {
                      final availabilityResult = await _apiService
                          .checkAssetAvailability(assetsToCheck);

                      // Inject original requested quantity and asset_name into each result
                      for (var item in availabilityResult) {
                        final matched = assetsToCheck.firstWhere(
                          (req) => req['asset_id'] == item['asset_id'],
                          orElse: () => <String, Object>{},
                        );
                        item['requested_quantity'] =
                            matched['requested_quantity'];
                        item['asset_name'] = matched['asset_name'];
                      }

                      // Separate lists
                      final unavailable = availabilityResult
                          .where((item) => item['status'] == 'unavailable')
                          .toList();
                      final partial = availabilityResult
                          .where((item) => item['status'] == 'partial')
                          .toList();

                      if (unavailable.isNotEmpty || partial.isNotEmpty) {
                        // Prepare available items as map for unified dialog and submission
                        final availableItems = _requestItems
                            .where((item) {
                              final name = item.selectedAsset!;
                              final id = _assetNameToId[name]!;
                              return !unavailable.any(
                                    (u) => u['asset_id'] == id,
                                  ) &&
                                  !partial.any((p) => p['asset_id'] == id);
                            })
                            .map((item) {
                              return {
                                'asset_id':
                                    _assetNameToId[item.selectedAsset!]!,
                                'requested_quantity': int.parse(item.quantity!),
                                'asset_name': item.selectedAsset!,
                              };
                            })
                            .toList();

                        _showStockWarningDialog(
                          unavailable,
                          partial,
                          availableItems,
                        );
                        return;
                      }

                      bool success = true;
                      for (var item in _requestItems) {
                        final assetId = _assetNameToId[item.selectedAsset!]!;
                        final qty = int.parse(item.quantity!);

                        final result = await _apiService.submitAssetRequest(
                          assetId: assetId,
                          quantity: qty,
                          remark: _remark,
                        );
                        if (!result) success = false;
                      }

                      if (!mounted) return;
                      Navigator.of(dialogContext).pop();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? '✅ All requests submitted'
                                : '❌ Some requests failed',
                          ),
                        ),
                      );

                      _fetchAssets();
                      setState(() {
                        _requestItems = [AssetRequestItem()];
                        _remark = null;
                      });
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error checking availability: $e'),
                        ),
                      );
                    }
                  },

                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int startEntry = (_currentPage * _itemsPerPage) + 1;
    final int endEntry =
        ((_currentPage * _itemsPerPage) + _filteredAndPaginatedAssets.length)
            .clamp(0, _allAssets.length);
    final int totalEntries = _allAssets.length;
    final int totalFilteredItems = _allAssets
        .where(
          (asset) =>
              asset.assets.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              asset.status.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              asset.sN.toString().contains(_searchQuery.toLowerCase()) ||
              (asset.remark?.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) ??
                  false),
        )
        .length;
    final int totalPages = (totalFilteredItems / _itemsPerPage).ceil();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & New Request
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Assets Request',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton.icon(
                    onPressed: _showNewRequestPopup,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('New Request'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Export Buttons
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildExportButton(
                      'Copy',
                      Colors.orange,
                      () => ExportHelper.copyToClipboard(_prepareExportData()),
                    ),
                    const SizedBox(width: 8),
                    _buildExportButton(
                      'CSV',
                      Colors.green,
                      () => ExportHelper.exportToCsv(
                        _prepareExportData(),
                        'MyAssets',
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildExportButton(
                      'Excel',
                      Colors.blue,
                      () => ExportHelper.exportToExcel(
                        _prepareExportData(),
                        'MyAssets',
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildExportButton(
                      'PDF',
                      Colors.red,
                      () => ExportHelper.exportToPdf(
                        _prepareExportData(),
                        'MyAssets',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Search Bar
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 16,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    _currentPage = 0;
                    _applyFiltersAndPagination();
                  });
                },
              ),
              const SizedBox(height: 20),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _filteredAndPaginatedAssets.isEmpty
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(20.0),
                                      child: Text('No assets found.'),
                                    ),
                                  )
                                : _buildAssetDataTable(),
                            const SizedBox(height: 10),
                            _buildPaginationControls(
                              startEntry,
                              endEntry,
                              totalEntries,
                              totalFilteredItems,
                              totalPages,
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportButton(String text, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      child: Text(text),
    );
  }

  Widget _buildAssetDataTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 20,
        dataRowMinHeight: 40,
        dataRowMaxHeight: 60,
        headingRowColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) => Colors.blue.shade100,
        ),
        columns: const [
          DataColumn(
            label: Text('S/N', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          DataColumn(
            label: Text(
              'Assets',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DataColumn(
            label: Text(
              'Status',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DataColumn(
            label: Text(
              'Quantity',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          DataColumn(
            label: Text(
              'Remark',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
        rows: _filteredAndPaginatedAssets.map((asset) {
          return DataRow(
            cells: [
              DataCell(Text(asset.sN.toString())),
              DataCell(Text(asset.assets)),
              DataCell(_buildStatusChip(asset.status)),
              DataCell(Text(asset.quantity?.toString() ?? 'N/A')),
              DataCell(
                Text(
                  asset.remark ?? 'N/A',
                  style: TextStyle(
                    color: asset.remark == 'Procurement Request'
                        ? Colors.orange
                        : Colors.black,
                    fontWeight: asset.remark == 'Procurement Request'
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPaginationControls(
    int startEntry,
    int endEntry,
    int totalEntries,
    int totalFilteredItems,
    int totalPages,
  ) {
    return Column(
      children: [
        Text(
          'Showing ${totalFilteredItems == 0 ? 0 : startEntry} to $endEntry of $totalFilteredItems entries',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: _currentPage > 0
                  ? () {
                      setState(() {
                        _currentPage--;
                        _applyFiltersAndPagination();
                      });
                    }
                  : null,
              child: const Text('Previous'),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${_currentPage + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: _currentPage < totalPages - 1
                  ? () {
                      setState(() {
                        _currentPage++;
                        _applyFiltersAndPagination();
                      });
                    }
                  : null,
              child: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }
}
