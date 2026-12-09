/// Base exception class for domain and application errors.
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, [this.code]);

  @override
  String toString() => message;
}

class ValidationException extends AppException {
  const ValidationException(super.message, [super.code]);
}

class InsufficientBalanceException extends AppException {
  const InsufficientBalanceException(
    super.message, [
    super.code = 'INSUFFICIENT_FUNDS',
  ]);
}

class InsufficientHoldingException extends AppException {
  const InsufficientHoldingException(
    super.message, [
    super.code = 'INSUFFICIENT_HOLDINGS',
  ]);
}

class StorageException extends AppException {
  const StorageException(super.message, [super.code = 'STORAGE_ERROR']);
}

class StockNotFoundException extends AppException {
  const StockNotFoundException(String symbol)
      : super('Stock symbol $symbol not found', 'STOCK_NOT_FOUND');
}