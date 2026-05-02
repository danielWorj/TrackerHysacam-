class ServerResponse {
  final String message;
  final bool success;

  const ServerResponse({required this.message, required this.success});

  factory ServerResponse.fromJson(Map<String, dynamic> json) {
    return ServerResponse(
      message: json['message'] as String? ?? '',
      success: json['success'] as bool? ?? false,
    );
  }

  @override
  String toString() => 'ServerResponse(message: $message, success: $success)';
}