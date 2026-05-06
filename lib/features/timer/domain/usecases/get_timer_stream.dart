import '../repositories/timer_repository.dart';

class GetTimerStream {
  final TimerRepository repository;

  // Constructor update karein
  GetTimerStream(this.repository);

  Stream<int> execute(int duration) {
    return repository.getTimerStream(duration);
  }
}