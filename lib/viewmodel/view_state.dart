
/// Kondisi umum yang digunakan View untuk menampilkan isi halaman.
enum ViewStatus {
  initial,
  loading,
  success,
  empty,
  error,
}

/// Membungkus data dan status proses agar View tidak mengelola query sendiri.
class ViewState<T> {
  const ViewState({
    required this.status,
    required this.data,
    this.message,
  });

  final ViewStatus status;
  final T data;
  final String? message;

  factory ViewState.initial(T data) =>
      ViewState(status: ViewStatus.initial, data: data);

  factory ViewState.loading(T data) =>
      ViewState(status: ViewStatus.loading, data: data);

  factory ViewState.success(T data) =>
      ViewState(status: ViewStatus.success, data: data);

  factory ViewState.empty(T data) =>
      ViewState(status: ViewStatus.empty, data: data);

  factory ViewState.error(T data, String message) => ViewState(
        status: ViewStatus.error,
        data: data,
        message: message,
      );

  bool get isInitial => status == ViewStatus.initial;
  bool get isLoading => status == ViewStatus.loading;
  bool get isSuccess => status == ViewStatus.success;
  bool get isEmpty => status == ViewStatus.empty;
  bool get hasError => status == ViewStatus.error;
}