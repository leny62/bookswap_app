enum SwapStatus {
  pending,
  accepted,
  rejected,
  cancelled;

  String get displayName {
    switch (this) {
      case SwapStatus.pending:
        return 'Pending';
      case SwapStatus.accepted:
        return 'Accepted';
      case SwapStatus.rejected:
        return 'Rejected';
      case SwapStatus.cancelled:
        return 'Cancelled';
    }
  }

  static SwapStatus fromString(String value) {
    switch (value) {
      case 'Pending':
        return SwapStatus.pending;
      case 'Accepted':
        return SwapStatus.accepted;
      case 'Rejected':
        return SwapStatus.rejected;
      case 'Cancelled':
        return SwapStatus.cancelled;
      default:
        return SwapStatus.pending;
    }
  }
}

class SwapOfferModel {
  final String id;
  final String requestedBookId;
  final String offeredBookId;
  final String requesterId;
  final String requesterName;
  final String ownerId;
  final String ownerName;
  final SwapStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  SwapOfferModel({
    required this.id,
    required this.requestedBookId,
    required this.offeredBookId,
    required this.requesterId,
    required this.requesterName,
    required this.ownerId,
    required this.ownerName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestedBookId': requestedBookId,
      'offeredBookId': offeredBookId,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'status': status.displayName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SwapOfferModel.fromMap(Map<String, dynamic> map, String id) {
    return SwapOfferModel(
      id: id,
      requestedBookId: map['requestedBookId'] ?? '',
      offeredBookId: map['offeredBookId'] ?? '',
      requesterId: map['requesterId'] ?? '',
      requesterName: map['requesterName'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      status: SwapStatus.fromString(map['status'] ?? 'Pending'),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  SwapOfferModel copyWith({
    String? id,
    String? requestedBookId,
    String? offeredBookId,
    String? requesterId,
    String? requesterName,
    String? ownerId,
    String? ownerName,
    SwapStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SwapOfferModel(
      id: id ?? this.id,
      requestedBookId: requestedBookId ?? this.requestedBookId,
      offeredBookId: offeredBookId ?? this.offeredBookId,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
