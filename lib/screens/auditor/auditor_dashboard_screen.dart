import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:innotegy/models/farm_model.dart';
import 'package:innotegy/services/kml_service.dart';
import 'package:innotegy/widgets/app_sidebar.dart';

class AuditorDashboardScreen
    extends
        StatefulWidget {
  final String myMapsId;

  const AuditorDashboardScreen({
    super.key,
    required this.myMapsId,
  });

  @override
  State<
    AuditorDashboardScreen
  >
  createState() => _AuditorDashboardScreenState();
}

class _AuditorDashboardScreenState
    extends
        State<
          AuditorDashboardScreen
        > {
  FarmModel? _selectedFarm;
  String _statusFilter = 'ALL';

  void _toggleFarmFilter(
    FarmModel farm,
  ) {
    setState(
      () {
        if (_selectedFarm?.id ==
            farm.id) {
          _selectedFarm = null;
        } else {
          _selectedFarm = farm;
        }
      },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final bool isDesktop =
        MediaQuery.of(
          context,
        ).size.width >=
        1024;
    return Scaffold(
      backgroundColor: const Color(
        0xFFF8F9FA,
      ),
      drawer: isDesktop
          ? null
          : const AppSidebarDrawer(
              activeRoute: 'Dashboard',
            ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyActions: true,
        title: const Text(
          'Auditor Compliance Overview',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color:
                  const Color(
                    0xFF1CB026,
                  ).withOpacity(
                    0.1,
                  ),
              borderRadius: BorderRadius.circular(
                20,
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 14,
                  color: Color(
                    0xFF1CB026,
                  ),
                ),
                SizedBox(
                  width: 4,
                ),
                Text(
                  'Read-Only Audit Mode',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(
                      0xFF1CB026,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder:
            (
              context,
              constraints,
            ) {
              final bool isMobile =
                  constraints.maxWidth <
                  700;
              final bool isTablet =
                  constraints.maxWidth >=
                      700 &&
                  constraints.maxWidth <
                      1100;

              return SingleChildScrollView(
                padding: EdgeInsets.all(
                  isMobile
                      ? 12
                      : 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AuditKpiSection(
                      crossAxisCount: isMobile
                          ? 2
                          : 4,
                      isCompact: isMobile,
                      selectedFarmName: _selectedFarm?.name,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    if (isMobile ||
                        isTablet) ...[
                      _AuditTaskTrailSection(
                        isMobile: true,
                        selectedFarm: _selectedFarm,
                        statusFilter: _statusFilter,
                        onStatusFilterChanged:
                            (
                              value,
                            ) {
                              setState(
                                () => _statusFilter = value,
                              );
                            },
                        onClearFarmFilter: () {
                          setState(
                            () => _selectedFarm = null,
                          );
                        },
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      _AuditedFarmsSection(
                        mapId: widget.myMapsId,
                        selectedFarmId: _selectedFarm?.id,
                        onViewAuditLog: _toggleFarmFilter,
                      ),
                    ] else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _AuditTaskTrailSection(
                              isMobile: false,
                              selectedFarm: _selectedFarm,
                              statusFilter: _statusFilter,
                              onStatusFilterChanged:
                                  (
                                    value,
                                  ) {
                                    setState(
                                      () => _statusFilter = value,
                                    );
                                  },
                              onClearFarmFilter: () {
                                setState(
                                  () => _selectedFarm = null,
                                );
                              },
                            ),
                          ),
                          const SizedBox(
                            width: 20,
                          ),
                          Expanded(
                            flex: 2,
                            child: _AuditedFarmsSection(
                              mapId: widget.myMapsId,
                              selectedFarmId: _selectedFarm?.id,
                              onViewAuditLog: _toggleFarmFilter,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
      ),
    );
  }
}

class _AuditKpiSection
    extends
        StatelessWidget {
  final int crossAxisCount;
  final bool isCompact;
  final String? selectedFarmName;

  const _AuditKpiSection({
    required this.crossAxisCount,
    required this.isCompact,
    this.selectedFarmName,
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
            'farmTasks',
          )
          .snapshots(),
      builder:
          (
            context,
            snapshot,
          ) {
            final allDocs =
                snapshot.data?.docs ??
                [];
            final docs =
                selectedFarmName ==
                    null
                ? allDocs
                : allDocs.where(
                    (
                      d,
                    ) {
                      final data =
                          d.data()
                              as Map<
                                String,
                                dynamic
                              >;
                      return (data['farmName'] ??
                              '') ==
                          selectedFarmName;
                    },
                  ).toList();

            final totalTasks = docs.length;
            final approvedCount = docs.where(
              (
                d,
              ) {
                final status =
                    (d.data()
                        as Map<
                          String,
                          dynamic
                        >)['status'] ??
                    '';
                return status ==
                    'Done - (Approved)';
              },
            ).length;
            final deniedCount = docs.where(
              (
                d,
              ) {
                final status =
                    (d.data()
                        as Map<
                          String,
                          dynamic
                        >)['status'] ??
                    '';
                return status.toString().toLowerCase().contains(
                  'denied',
                );
              },
            ).length;
            final pendingCount =
                totalTasks -
                approvedCount -
                deniedCount;

            final kpis = [
              (
                'Total Logged Tasks',
                '$totalTasks',
                Icons.assignment_outlined,
                Colors.blueGrey,
              ),
              (
                'Approved Tasks',
                '$approvedCount',
                Icons.check_circle_outline,
                const Color(
                  0xFF1CB026,
                ),
              ),
              (
                'Denied / Flagged',
                '$deniedCount',
                Icons.cancel_outlined,
                Colors.redAccent,
              ),
              (
                'Pending Review',
                '$pendingCount',
                Icons.pending_actions_outlined,
                Colors.orange,
              ),
            ];

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: kpis.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: isCompact
                    ? 88
                    : 96,
              ),
              itemBuilder:
                  (
                    context,
                    index,
                  ) {
                    final item = kpis[index];
                    return Container(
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
                    );
                  },
            );
          },
    );
  }
}

class _AuditTaskTrailSection
    extends
        StatelessWidget {
  final bool isMobile;
  final FarmModel? selectedFarm;
  final String statusFilter;
  final ValueChanged<
    String
  >
  onStatusFilterChanged;
  final VoidCallback onClearFarmFilter;

  const _AuditTaskTrailSection({
    required this.isMobile,
    required this.selectedFarm,
    required this.statusFilter,
    required this.onStatusFilterChanged,
    required this.onClearFarmFilter,
  });

  String _formatTimestamp(
    dynamic ts,
  ) {
    if (ts
        is Timestamp) {
      final dt = ts.toDate();
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '—';
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding: EdgeInsets.all(
        isMobile
            ? 12
            : 16,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Task Approval & Denial Audit Log',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(
                width: 8,
              ),
              DropdownButton<
                String
              >(
                value: statusFilter,
                underline: const SizedBox.shrink(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'ALL',
                    child: Text(
                      'All Statuses',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'APPROVED',
                    child: Text(
                      'Done - (Approved)',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'DENIED',
                    child: Text(
                      'Denied',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'PENDING',
                    child: Text(
                      'Pending',
                    ),
                  ),
                ],
                onChanged:
                    (
                      val,
                    ) {
                      if (val !=
                          null)
                        onStatusFilterChanged(
                          val,
                        );
                    },
              ),
            ],
          ),
          if (selectedFarm !=
              null) ...[
            const SizedBox(
              height: 8,
            ),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text(
                    'Farm: ${selectedFarm!.name}',
                    style: const TextStyle(
                      fontSize: 11,
                    ),
                  ),
                  onDeleted: onClearFarmFilter,
                  deleteIconColor: const Color(
                    0xFF1CB026,
                  ),
                  backgroundColor:
                      const Color(
                        0xFF1CB026,
                      ).withOpacity(
                        0.1,
                      ),
                  side: BorderSide.none,
                ),
              ],
            ),
          ],
          const Divider(
            height: 16,
          ),
          StreamBuilder<
            QuerySnapshot
          >(
            stream: FirebaseFirestore.instance
                .collection(
                  'farmTasks',
                )
                .orderBy(
                  'createdAt',
                  descending: true,
                )
                .limit(
                  50,
                )
                .snapshots(),
            builder:
                (
                  context,
                  snapshot,
                ) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(
                        20,
                      ),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final rawDocs =
                      snapshot.data?.docs ??
                      [];
                  final docs = rawDocs.where(
                    (
                      doc,
                    ) {
                      final data =
                          doc.data()
                              as Map<
                                String,
                                dynamic
                              >;
                      final status =
                          (data['status'] ??
                                  'Pending')
                              .toString();
                      final farmName =
                          (data['farmName'] ??
                                  '')
                              .toString();

                      final matchesFarm =
                          selectedFarm ==
                              null ||
                          farmName ==
                              selectedFarm!.name;

                      final bool isApproved =
                          status ==
                          'Done - (Approved)';
                      final bool isDenied = status.toLowerCase().contains(
                        'denied',
                      );

                      final matchesStatus = switch (statusFilter) {
                        'APPROVED' => isApproved,
                        'DENIED' => isDenied,
                        'PENDING' =>
                          !isApproved &&
                              !isDenied,
                        _ => true,
                      };

                      return matchesFarm &&
                          matchesStatus;
                    },
                  ).toList();

                  if (docs.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(
                        16,
                      ),
                      child: Text(
                        'No matching task audit records found.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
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
                        ) => const Divider(
                          height: 14,
                        ),
                    itemBuilder:
                        (
                          context,
                          index,
                        ) {
                          final data =
                              docs[index].data()
                                  as Map<
                                    String,
                                    dynamic
                                  >;
                          final title =
                              data['title'] ??
                              'Untitled Task';
                          final farmName =
                              data['farmName'] ??
                              'Unknown Farm';
                          final workerName =
                              data['assignedToName'] ??
                              'Unassigned';
                          final status =
                              data['status'] ??
                              'Pending';

                          final bool isApproved =
                              status ==
                              'Done - (Approved)';
                          final bool isDenied = status.toString().toLowerCase().contains(
                            'denied',
                          );

                          final String reviewerName = isApproved
                              ? (data['approvedByName'] ??
                                    'Admin')
                              : isDenied
                              ? (data['deniedByName'] ??
                                    'Admin')
                              : 'Awaiting Review';

                          final String reviewedAt = isApproved
                              ? _formatTimestamp(
                                  data['approvedAt'],
                                )
                              : isDenied
                              ? _formatTimestamp(
                                  data['deniedAt'],
                                )
                              : '—';

                          final Color badgeColor = isApproved
                              ? const Color(
                                  0xFF1CB026,
                                )
                              : isDenied
                              ? Colors.redAccent
                              : Colors.orange;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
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
                                  const SizedBox(
                                    width: 8,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeColor.withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        6,
                                      ),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: badgeColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              Text(
                                'Farm: $farmName  •  Worker: $workerName',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              Wrap(
                                spacing: 12,
                                runSpacing: 2,
                                children: [
                                  Text(
                                    'Reviewed By: $reviewerName',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                  Text(
                                    'Timestamp: $reviewedAt',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                  );
                },
          ),
        ],
      ),
    );
  }
}

class _AuditedFarmsSection
    extends
        StatefulWidget {
  final String mapId;
  final String? selectedFarmId;
  final void Function(
    FarmModel farm,
  )
  onViewAuditLog;

  const _AuditedFarmsSection({
    required this.mapId,
    required this.selectedFarmId,
    required this.onViewAuditLog,
  });

  @override
  State<
    _AuditedFarmsSection
  >
  createState() => _AuditedFarmsSectionState();
}

class _AuditedFarmsSectionState
    extends
        State<
          _AuditedFarmsSection
        > {
  late Future<
    List<
      FarmModel
    >
  >
  _farmsFuture;

  @override
  void initState() {
    super.initState();
    _farmsFuture = KmlService.fetchMyMapsFarms(
      widget.mapId,
    );
  }

  @override
  void didUpdateWidget(
    covariant _AuditedFarmsSection oldWidget,
  ) {
    super.didUpdateWidget(
      oldWidget,
    );
    if (oldWidget.mapId !=
        widget.mapId) {
      setState(
        () {
          _farmsFuture = KmlService.fetchMyMapsFarms(
            widget.mapId,
          );
        },
      );
    }
  }

  void _refreshFarms() {
    setState(
      () {
        _farmsFuture = KmlService.fetchMyMapsFarms(
          widget.mapId,
        );
      },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Monitored Farm Sites',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              onPressed: _refreshFarms,
              icon: const Icon(
                Icons.refresh,
                size: 18,
                color: Color(
                  0xFF1CB026,
                ),
              ),
              tooltip: 'Reload My Maps KML',
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(
                4,
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 12,
        ),
        FutureBuilder<
          List<
            FarmModel
          >
        >(
          future: _farmsFuture,
          builder:
              (
                context,
                snapshot,
              ) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Container(
                    padding: const EdgeInsets.all(
                      20,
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
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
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
                        const Text(
                          'Could not load My Maps farms',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                          ),
                        ),
                        const SizedBox(
                          height: 4,
                        ),
                        Text(
                          '${snapshot.error}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        TextButton(
                          onPressed: _refreshFarms,
                          child: const Text(
                            'Retry',
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final farms =
                    snapshot.data ??
                    [];
                if (farms.isEmpty) {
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
                    child: Text(
                      'No farm polygons found for map ID "${widget.mapId}".',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: farms.length,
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
                        final farm = farms[index];
                        final bool isSelected =
                            widget.selectedFarmId ==
                            farm.id;

                        return Container(
                          padding: const EdgeInsets.all(
                            12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              12,
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(
                                      0xFF1CB026,
                                    )
                                  : const Color(
                                      0xFFEFEFEF,
                                    ),
                              width: isSelected
                                  ? 1.5
                                  : 1.0,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.eco_outlined,
                                    size: 15,
                                    color: Color(
                                      0xFF1CB026,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 6,
                                  ),
                                  Expanded(
                                    child: Text(
                                      farm.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 2,
                              ),
                              Text(
                                farm.locationName,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[500],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Divider(
                                height: 12,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'AREA',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey[500],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${farm.areaInHectares.toStringAsFixed(2)} ha',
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
                                    'BOUNDARY POINTS',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey[500],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${farm.points.length} pts',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(
                                        0xFF1CB026,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              Text(
                                'Center: ${farm.latitude.toStringAsFixed(4)}, ${farm.longitude.toStringAsFixed(4)}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[500],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(
                                height: 6,
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => widget.onViewAuditLog(
                                    farm,
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(
                                      50,
                                      20,
                                    ),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        isSelected
                                            ? 'Clear Filter'
                                            : 'View Audit Log',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(
                                            0xFF1CB026,
                                          ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 2,
                                      ),
                                      Icon(
                                        isSelected
                                            ? Icons.close
                                            : Icons.arrow_forward,
                                        size: 10,
                                        color: const Color(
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
        ),
      ],
    );
  }
}
