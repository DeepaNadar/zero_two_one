abstract final class AppRoutes {
  static const auth = '/';
  static const dashboard = '/dashboard';
  static const settings = '/settings';
  static const manageWatchlists = '/watchlists/manage';
  static const editWatchlist = '/watchlists/edit';
  static const stockPicker = '/stocks/pick';

  /// Expects the stock symbol as a String in route arguments.
  static const orderTicket = '/orders/ticket';
  static const orderConfirmation = '/orders/confirmation';

  /// Expects the executed order ID as a String in route arguments.
  static const orderDetails = '/orders/details';
}
