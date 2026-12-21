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

/// For example `45s`, `12m` or `3h 5m`.
String formatDuration(int seconds) {
  if (seconds < 60) return '${seconds}s';
  final minutes = seconds ~/ 60;
  if (minutes < 60) return '${minutes}m';
  return '${minutes ~/ 60}h ${minutes % 60}m';
}

/// For example `2:05`.
String formatCountdown(Duration left) =>
    '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
