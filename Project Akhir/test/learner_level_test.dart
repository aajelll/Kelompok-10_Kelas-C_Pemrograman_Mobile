import 'package:flutter_test/flutter_test.dart';
import 'package:voca/features/progress/models/learner_level.dart';

void main() {
  test('batas tiap level', () {
    expect(LearnerLevel.fromTotalCorrect(0), LearnerLevel.beginner);
    expect(LearnerLevel.fromTotalCorrect(19), LearnerLevel.beginner);
    expect(LearnerLevel.fromTotalCorrect(20), LearnerLevel.elementary);
    expect(LearnerLevel.fromTotalCorrect(49), LearnerLevel.elementary);
    expect(LearnerLevel.fromTotalCorrect(50), LearnerLevel.intermediate);
    expect(LearnerLevel.fromTotalCorrect(99), LearnerLevel.intermediate);
    expect(LearnerLevel.fromTotalCorrect(100), LearnerLevel.advanced);
    expect(LearnerLevel.fromTotalCorrect(199), LearnerLevel.advanced);
    expect(LearnerLevel.fromTotalCorrect(200), LearnerLevel.expert);
    expect(LearnerLevel.fromTotalCorrect(5000), LearnerLevel.expert);
  });

  test('label sesuai nama level', () {
    expect(LearnerLevel.beginner.label, 'Beginner');
    expect(LearnerLevel.expert.label, 'Expert');
  });
}