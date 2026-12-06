import 'package:mishkat/features/classic_recitations/data/models/classic_downloads_usage_model.dart';

// States of the saved timeless recordings shown in the settings.
sealed class ClassicDownloadsUsageState {
  // Creates the state.
  const ClassicDownloadsUsageState();
}

// Before the usage is read.
class ClassicDownloadsUsageInitial extends ClassicDownloadsUsageState {
  // Creates the state.
  const ClassicDownloadsUsageInitial();
}

// While the usage is read or the downloads are removed.
class ClassicDownloadsUsageLoading extends ClassicDownloadsUsageState {
  // Creates the state.
  const ClassicDownloadsUsageLoading();
}

// The number of saved recordings and the space they take.
class ClassicDownloadsUsageSuccess extends ClassicDownloadsUsageState {
  final ClassicDownloadsUsageModel usage;

  // Creates the state.
  const ClassicDownloadsUsageSuccess(this.usage);
}

// Reading or removing the downloads failed; message is a translation key.
class ClassicDownloadsUsageError extends ClassicDownloadsUsageState {
  final String message;

  // Creates the state.
  const ClassicDownloadsUsageError(this.message);
}
