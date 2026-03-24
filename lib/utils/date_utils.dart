class AppDateUtils {

  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }


  static DateTime yesterday() {
    final now = DateTime.now().subtract(Duration(days: 1));
    return DateTime(now.year, now.month, now.day);
  }
}