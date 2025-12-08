/// 관심사 점수 설정 상태
class InterestScores {
  final double dinosaur;
  final double space;
  final double animals;
  final double marine;
  final double art;
  final double crafts;
  final double history;
  final double science;
  final double sports;

  const InterestScores({
    this.dinosaur = 0.0,
    this.space = 0.0,
    this.animals = 0.0,
    this.marine = 0.0,
    this.art = 0.0,
    this.crafts = 0.0,
    this.history = 0.0,
    this.science = 0.0,
    this.sports = 0.0,
  });

  InterestScores copyWith({
    double? dinosaur,
    double? space,
    double? animals,
    double? marine,
    double? art,
    double? crafts,
    double? history,
    double? science,
    double? sports,
  }) {
    return InterestScores(
      dinosaur: dinosaur ?? this.dinosaur,
      space: space ?? this.space,
      animals: animals ?? this.animals,
      marine: marine ?? this.marine,
      art: art ?? this.art,
      crafts: crafts ?? this.crafts,
      history: history ?? this.history,
      science: science ?? this.science,
      sports: sports ?? this.sports,
    );
  }

  /// 카테고리별 점수 가져오기
  double getScore(String category) {
    switch (category) {
      case 'dinosaur':
        return dinosaur;
      case 'space':
        return space;
      case 'animals':
        return animals;
      case 'marine':
        return marine;
      case 'art':
        return art;
      case 'crafts':
        return crafts;
      case 'history':
        return history;
      case 'science':
        return science;
      case 'sports':
        return sports;
      default:
        return 0.0;
    }
  }

  /// 카테고리별 점수 업데이트
  InterestScores updateScore(String category, double score) {
    switch (category) {
      case 'dinosaur':
        return copyWith(dinosaur: score);
      case 'space':
        return copyWith(space: score);
      case 'animals':
        return copyWith(animals: score);
      case 'marine':
        return copyWith(marine: score);
      case 'art':
        return copyWith(art: score);
      case 'crafts':
        return copyWith(crafts: score);
      case 'history':
        return copyWith(history: score);
      case 'science':
        return copyWith(science: score);
      case 'sports':
        return copyWith(sports: score);
      default:
        return this;
    }
  }
}
