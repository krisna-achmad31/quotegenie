enum QuoteStatus {
  newRequest,     // NEW
  inProgress,     // IN_PROGRESS (Assigned to salesman)
  sent,           // SENT
  viewed,         // VIEWED by customer
  shortlisted,    // SHORTLISTED by customer
  accepted,       // ACCEPTED by customer
  closed,         // CLOSED (Deal done)
  expired,        // EXPIRED
}

extension QuoteStatusX on QuoteStatus {
  String get displayName {
    switch (this) {
      case QuoteStatus.newRequest: return 'NEW';
      case QuoteStatus.inProgress: return 'IN PROGRESS';
      case QuoteStatus.sent: return 'SENT';
      case QuoteStatus.viewed: return 'VIEWED';
      case QuoteStatus.shortlisted: return 'SHORTLISTED';
      case QuoteStatus.accepted: return 'ACCEPTED';
      case QuoteStatus.closed: return 'CLOSED';
      case QuoteStatus.expired: return 'EXPIRED';
    }
  }
}
