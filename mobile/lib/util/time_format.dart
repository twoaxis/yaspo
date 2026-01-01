import 'package:intl/intl.dart';

String formatTimeAgo({required String createdAt}) {
  DateTime date = DateTime.parse(createdAt).toLocal();
  Duration diff = DateTime.now().difference(date);

  if (diff.inSeconds < 60) {
    return 'Just now';
  } else if (diff.inMinutes < 60) {
    return '${diff.inMinutes} minutes ago';
  } else if (diff.inHours < 24) {
    return '${diff.inHours} hours ago';
  } else if (diff.inDays < 7) {
    return '${diff.inDays} days ago';
  } else {
    return DateFormat("MM/dd/yyyy 'at' hh:mm a").format(date);
  }
}
