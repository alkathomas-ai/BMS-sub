/// Small helpers for the proposed REST payloads (see the `remote_*` files).
typedef Json = Map<String, dynamic>;

extension JsonRead on Json {
  String str(String k, [String fallback = '']) => (this[k] as String?) ?? fallback;
  String? strOrNull(String k) => this[k] as String?;
  int integer(String k, [int fallback = 0]) => (this[k] as num?)?.toInt() ?? fallback;
  int? intOrNull(String k) => (this[k] as num?)?.toInt();
  double dbl(String k, [double fallback = 0]) => (this[k] as num?)?.toDouble() ?? fallback;
  bool flag(String k, [bool fallback = false]) => (this[k] as bool?) ?? fallback;
  DateTime date(String k) => DateTime.parse(this[k] as String);
  DateTime? dateOrNull(String k) => this[k] == null ? null : DateTime.parse(this[k] as String);
  List<Json> list(String k) => ((this[k] as List<dynamic>?) ?? const []).cast<Json>();
  Json obj(String k) => this[k] as Json;
  T enumOf<T extends Enum>(String k, List<T> values, T fallback) =>
      values.where((v) => v.name == this[k]).firstOrNull ?? fallback;
}
