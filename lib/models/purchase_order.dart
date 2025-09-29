import 'item.dart';
import 'user.dart';

class PurchaseOrder {
  final String id;
  final String itemId;
  final Item item;
  final String itemClass;
  final double standardPrice;
  final double lastPOQuantities;
  final double lastPrice;
  final double consumedQuantities;
  final double availableQuantities;
  final double poQuantities;
  final double currentPrice;
  final double total;
  final POStatus status;
  final String createdBy;
  final String branch;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<POApproval> approvals;
  final List<POComment> comments;
  final PriceVariance? priceVariance;

  PurchaseOrder({
    required this.id,
    required this.itemId,
    required this.item,
    required this.itemClass,
    required this.standardPrice,
    required this.lastPOQuantities,
    required this.lastPrice,
    required this.consumedQuantities,
    required this.availableQuantities,
    required this.poQuantities,
    required this.currentPrice,
    required this.total,
    required this.status,
    required this.createdBy,
    required this.branch,
    required this.createdAt,
    this.updatedAt,
    this.approvals = const [],
    this.comments = const [],
    this.priceVariance,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    return PurchaseOrder(
      id: json['id'],
      itemId: json['itemId'],
      item: Item.fromJson(json['item']),
      itemClass: json['itemClass'],
      standardPrice: json['standardPrice'].toDouble(),
      lastPOQuantities: json['lastPOQuantities'].toDouble(),
      lastPrice: json['lastPrice'].toDouble(),
      consumedQuantities: json['consumedQuantities'].toDouble(),
      availableQuantities: json['availableQuantities'].toDouble(),
      poQuantities: json['poQuantities'].toDouble(),
      currentPrice: json['currentPrice'].toDouble(),
      total: json['total'].toDouble(),
      status: POStatus.values.firstWhere((e) => e.name == json['status']),
      createdBy: json['createdBy'],
      branch: json['branch'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      approvals: (json['approvals'] as List<dynamic>?)
          ?.map((e) => POApproval.fromJson(e))
          .toList() ?? [],
      comments: (json['comments'] as List<dynamic>?)
          ?.map((e) => POComment.fromJson(e))
          .toList() ?? [],
      priceVariance: json['priceVariance'] != null 
          ? PriceVariance(
              standardPrice: json['priceVariance']['standardPrice'].toDouble(),
              currentPrice: json['priceVariance']['currentPrice'].toDouble(),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
      'item': item.toJson(),
      'itemClass': itemClass,
      'standardPrice': standardPrice,
      'lastPOQuantities': lastPOQuantities,
      'lastPrice': lastPrice,
      'consumedQuantities': consumedQuantities,
      'availableQuantities': availableQuantities,
      'poQuantities': poQuantities,
      'currentPrice': currentPrice,
      'total': total,
      'status': status.name,
      'createdBy': createdBy,
      'branch': branch,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'approvals': approvals.map((e) => e.toJson()).toList(),
      'comments': comments.map((e) => e.toJson()).toList(),
      'priceVariance': priceVariance != null ? {
        'standardPrice': priceVariance!.standardPrice,
        'currentPrice': priceVariance!.currentPrice,
        'difference': priceVariance!.difference,
        'percentage': priceVariance!.percentage,
        'flag': priceVariance!.flag.name,
      } : null,
    };
  }

  PurchaseOrder copyWith({
    String? id,
    String? itemId,
    Item? item,
    String? itemClass,
    double? standardPrice,
    double? lastPOQuantities,
    double? lastPrice,
    double? consumedQuantities,
    double? availableQuantities,
    double? poQuantities,
    double? currentPrice,
    double? total,
    POStatus? status,
    String? createdBy,
    String? branch,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<POApproval>? approvals,
    List<POComment>? comments,
    PriceVariance? priceVariance,
  }) {
    return PurchaseOrder(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      item: item ?? this.item,
      itemClass: itemClass ?? this.itemClass,
      standardPrice: standardPrice ?? this.standardPrice,
      lastPOQuantities: lastPOQuantities ?? this.lastPOQuantities,
      lastPrice: lastPrice ?? this.lastPrice,
      consumedQuantities: consumedQuantities ?? this.consumedQuantities,
      availableQuantities: availableQuantities ?? this.availableQuantities,
      poQuantities: poQuantities ?? this.poQuantities,
      currentPrice: currentPrice ?? this.currentPrice,
      total: total ?? this.total,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      branch: branch ?? this.branch,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      approvals: approvals ?? this.approvals,
      comments: comments ?? this.comments,
      priceVariance: priceVariance ?? this.priceVariance,
    );
  }
}

enum POStatus {
  draft,
  pendingApproval,
  approved,
  rejected,
  delivered,
  cancelled;

  String get displayName {
    switch (this) {
      case POStatus.draft:
        return 'Draft';
      case POStatus.pendingApproval:
        return 'Pending Approval';
      case POStatus.approved:
        return 'Approved';
      case POStatus.rejected:
        return 'Rejected';
      case POStatus.delivered:
        return 'Delivered';
      case POStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class POApproval {
  final String id;
  final String poId;
  final String approvedBy;
  final String role;
  final DateTime approvedAt;
  final String? comment;

  POApproval({
    required this.id,
    required this.poId,
    required this.approvedBy,
    required this.role,
    required this.approvedAt,
    this.comment,
  });

  factory POApproval.fromJson(Map<String, dynamic> json) {
    return POApproval(
      id: json['id'],
      poId: json['poId'],
      approvedBy: json['approvedBy'],
      role: json['role'],
      approvedAt: DateTime.parse(json['approvedAt']),
      comment: json['comment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'poId': poId,
      'approvedBy': approvedBy,
      'role': role,
      'approvedAt': approvedAt.toIso8601String(),
      'comment': comment,
    };
  }
}

class POComment {
  final String id;
  final String poId;
  final String userId;
  final String userName;
  final String comment;
  final DateTime createdAt;

  POComment({
    required this.id,
    required this.poId,
    required this.userId,
    required this.userName,
    required this.comment,
    required this.createdAt,
  });

  factory POComment.fromJson(Map<String, dynamic> json) {
    return POComment(
      id: json['id'],
      poId: json['poId'],
      userId: json['userId'],
      userName: json['userName'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'poId': poId,
      'userId': userId,
      'userName': userName,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
