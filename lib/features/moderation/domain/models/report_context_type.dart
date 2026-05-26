/// Where the report was filed from (stored in Firestore).
enum ReportContextType {
  chat,
  book,
  swapRequest,
  club,
  profile,
}

extension ReportContextTypeX on ReportContextType {
  String get value {
    switch (this) {
      case ReportContextType.chat:
        return 'chat';
      case ReportContextType.book:
        return 'book';
      case ReportContextType.swapRequest:
        return 'swap_request';
      case ReportContextType.club:
        return 'club';
      case ReportContextType.profile:
        return 'profile';
    }
  }
}
