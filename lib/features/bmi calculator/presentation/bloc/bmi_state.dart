import '../../domain/entities/bmi_result_entity.dart';

abstract class BMIState {
  const BMIState();
}


class BMIInitial extends BMIState {
  const BMIInitial();
}


class BMILoading extends BMIState {
  const BMILoading();
}


class BMISuccess extends BMIState {
  final BMIResultEntity result;
  const BMISuccess(this.result);
}


class BMIError extends BMIState {
  final String message;
  const BMIError(this.message);
}