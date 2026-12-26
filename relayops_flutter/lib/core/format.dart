const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// For example `20 Dec, 19:45`, in the device's time zone.
String formatTime(DateTime time) {
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.day} ${_months[local.month - 1]}, '
      '${two(local.hour)}:${two(local.minute)}';
}

/// For example `45s`, `12m`, `3h 5m` or `2d 4h`.
String formatDuration(int seconds) {
  if (seconds < 60) return '${seconds}s';
  final minutes = seconds ~/ 60;
  if (minutes < 60) return '${minutes}m';
  final hours = minutes ~/ 60;
  if (hours < 48) return '${hours}h ${minutes % 60}m';
  return '${hours ~/ 24}d ${hours % 24}h';
}

/// For example `Just now` or `12m ago`, and the date after a day.
String formatAgo(DateTime time) {
  final past = DateTime.now().difference(time);
  if (past.inMinutes < 1) return 'Just now';
  if (past.inMinutes < 60) return '${past.inMinutes}m ago';
  if (past.inHours < 24) return '${past.inHours}h ago';
  return formatTime(time);
}

/// For example `2:05`.
String formatCountdown(Duration left) =>
    '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
