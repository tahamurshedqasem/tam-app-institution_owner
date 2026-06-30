/// نموذج الترقيم (Pagination) للاستخدام مع جميع الـ API endpoints
class PaginationModel<T> {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;
  final bool hasMorePages;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final List<T> data;

  PaginationModel({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
    required this.hasMorePages,
    this.nextPageUrl,
    this.prevPageUrl,
    required this.data,
  });

  factory PaginationModel.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final meta = json['meta'] ?? json['data']['meta'] ?? json;
    final dataList = json['data'] ?? json['data']['data'] ?? [];

    return PaginationModel<T>(
      currentPage: meta['current_page'] ?? 1,
      lastPage: meta['last_page'] ?? 1,
      perPage: meta['per_page'] ?? 15,
      total: meta['total'] ?? 0,
      from: meta['from'] ?? 0,
      to: meta['to'] ?? 0,
      hasMorePages: (meta['current_page'] ?? 1) < (meta['last_page'] ?? 1),
      nextPageUrl: meta['next_page_url'],
      prevPageUrl: meta['prev_page_url'],
      data: dataList.map<T>((item) => fromJsonT(item)).toList(),
    );
  }

  /// إنشاء نسخة جديدة مع بيانات محدثة
  PaginationModel<T> copyWith({
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
    int? from,
    int? to,
    bool? hasMorePages,
    String? nextPageUrl,
    String? prevPageUrl,
    List<T>? data,
  }) {
    return PaginationModel<T>(
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
      from: from ?? this.from,
      to: to ?? this.to,
      hasMorePages: hasMorePages ?? this.hasMorePages,
      nextPageUrl: nextPageUrl ?? this.nextPageUrl,
      prevPageUrl: prevPageUrl ?? this.prevPageUrl,
      data: data ?? this.data,
    );
  }

  /// الحصول على الصفحة التالية (للتحميل)
  int get nextPage => currentPage + 1;

  /// الحصول على الصفحة السابقة
  int get previousPage => currentPage - 1;

  /// هل توجد صفحة تالية؟
  bool get hasNextPage => currentPage < lastPage;

  /// هل توجد صفحة سابقة؟
  bool get hasPreviousPage => currentPage > 1;

  /// نسبة التقدم في التحميل (0-100)
  double get progress => total > 0 ? (data.length / total) * 100 : 0;

  /// عدد العناصر المتبقية
  int get remainingItems => total - data.length;

  /// نص وصف الترقيم (مثال: عرض 1-15 من 100)
  String get paginationText {
    if (total == 0) return 'لا توجد بيانات';
    return 'عرض $from-$to من $total';
  }
}

/// نموذج ترقيم مبسط (لـ Laravel API)
class SimplePaginationModel<T> {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final List<T> data;

  SimplePaginationModel({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.data,
  });

  factory SimplePaginationModel.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return SimplePaginationModel<T>(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 15,
      total: json['total'] ?? 0,
      data: (json['data'] as List).map<T>((item) => fromJsonT(item)).toList(),
    );
  }

  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
  int get nextPage => currentPage + 1;
  int get previousPage => currentPage - 1;

  String get paginationText {
    if (total == 0) return 'لا توجد بيانات';
    final from = (currentPage - 1) * perPage + 1;
    final to = (currentPage * perPage) > total ? total : currentPage * perPage;
    return 'عرض $from-$to من $total';
  }
}

/// رابط الترقيم (للـ Links)
class PaginationLink {
  final String? url;
  final String label;
  final bool active;

  PaginationLink({this.url, required this.label, required this.active});

  factory PaginationLink.fromJson(Map<String, dynamic> json) {
    return PaginationLink(
      url: json['url'],
      label: json['label'] ?? '',
      active: json['active'] ?? false,
    );
  }
}

/// نموذج ترقيم كامل مع الروابط
class FullPaginationModel<T> {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;
  final List<T> data;
  final List<PaginationLink> links;

  FullPaginationModel({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
    required this.data,
    required this.links,
  });

  factory FullPaginationModel.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final links =
        (json['links'] as List?)
            ?.map((link) => PaginationLink.fromJson(link))
            .toList() ??
        [];

    return FullPaginationModel<T>(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 15,
      total: json['total'] ?? 0,
      from: json['from'] ?? 0,
      to: json['to'] ?? 0,
      data: (json['data'] as List).map<T>((item) => fromJsonT(item)).toList(),
      links: links,
    );
  }

  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
  int get nextPage => currentPage + 1;
  int get previousPage => currentPage - 1;

  String get paginationText {
    if (total == 0) return 'لا توجد بيانات';
    return 'عرض $from-$to من $total';
  }
}

/// Meta data للـ Pagination (لـ Laravel API)
class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;
  final String? path;
  final String? firstPageUrl;
  final String? lastPageUrl;
  final String? nextPageUrl;
  final String? prevPageUrl;

  PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
    this.path,
    this.firstPageUrl,
    this.lastPageUrl,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 15,
      total: json['total'] ?? 0,
      from: json['from'] ?? 0,
      to: json['to'] ?? 0,
      path: json['path'],
      firstPageUrl: json['first_page_url'],
      lastPageUrl: json['last_page_url'],
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
    );
  }

  bool get hasNextPage => nextPageUrl != null;
  bool get hasPreviousPage => prevPageUrl != null;

  String get paginationText {
    if (total == 0) return 'لا توجد بيانات';
    return 'عرض $from-$to من $total';
  }
}

/// مساعد (Helper) للتعامل مع الترقيم
class PaginationHelper {
  /// حساب عدد الصفحات
  static int calculateLastPage(int total, int perPage) {
    if (total == 0) return 1;
    return (total + perPage - 1) ~/ perPage;
  }

  /// حساب رقم البداية للصفحة الحالية
  static int calculateFrom(int currentPage, int perPage) {
    return (currentPage - 1) * perPage + 1;
  }

  /// حساب رقم النهاية للصفحة الحالية
  static int calculateTo(int currentPage, int perPage, int total) {
    final to = currentPage * perPage;
    return to > total ? total : to;
  }

  /// إنشاء كائن PaginationModel من الاستجابة
  static PaginationModel<T> fromResponse<T>(
    Map<String, dynamic> response,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PaginationModel<T>.fromJson(response, fromJsonT);
  }

  /// إنشاء معلمات الطلب للـ API
  static Map<String, dynamic> getQueryParams({
    int page = 1,
    int perPage = 15,
    String? search,
    String? sortBy,
    String? sortDirection,
    Map<String, dynamic>? filters,
  }) {
    final params = <String, dynamic>{'page': page, 'per_page': perPage};

    if (search != null && search.isNotEmpty) {
      params['search'] = search;
    }

    if (sortBy != null && sortBy.isNotEmpty) {
      params['sort_by'] = sortBy;
      params['sort_direction'] = sortDirection ?? 'desc';
    }

    if (filters != null) {
      params.addAll(filters);
    }

    return params;
  }
}
