class BackwardChaining {
  // ==================== MBTI BACKWARD CHAINING ====================

  /// Backward Chaining untuk MBTI
  /// Dimulai dari goal (tipe kepribadian) dan cek kondisi mundur
  static Map<String, dynamic> calculateMBTI(Map<String, bool> answers) {
    // Define rules: setiap tipe MBTI memiliki kondisi yang harus dipenuhi
    final mbtiRules = {
      'INTJ': {
        'required': ['M1', 'M2', 'M3', 'M4', 'M5'],
        'threshold': 0.8, // 80% harus match
      },
      'INFJ': {
        'required': ['M1', 'M2', 'M6', 'M7', 'M8'],
        'threshold': 0.8,
      },
      'ENFP': {
        'required': ['M9', 'M10', 'M6', 'M7', 'M11'],
        'threshold': 0.8,
      },
      'ISTJ': {
        'required': ['M1', 'M3', 'M4', 'M12', 'M13'],
        'threshold': 0.8,
      },
    };

    print('🔍 Starting MBTI Backward Chaining...');

    // Backward Chaining: mulai dari goal dan cek kondisi
    for (var entry in mbtiRules.entries) {
      String goalType = entry.key;
      List<String> requiredConditions = entry.value['required'] as List<String>;
      double threshold = entry.value['threshold'] as double;

      print('  Testing goal: $goalType');

      // Cek apakah semua kondisi terpenuhi (backward checking)
      if (_verifyGoal(goalType, requiredConditions, threshold, answers)) {
        print('  ✅ Goal $goalType verified!');
        return {
          'type': goalType,
          'matchPercentage':
              _calculateMatchPercentage(requiredConditions, answers),
          'method': 'Backward Chaining'
        };
      } else {
        print('  ❌ Goal $goalType rejected');
      }
    }

    // Jika tidak ada goal yang tercapai, gunakan fallback
    print('  ⚠️ No goal verified, using best match');
    return _findBestMatch(mbtiRules, answers);
  }

  /// Verifikasi goal dengan backward reasoning
  static bool _verifyGoal(
    String goal,
    List<String> conditions,
    double threshold,
    Map<String, bool> answers,
  ) {
    int matchCount = 0;
    int totalConditions = conditions.length;

    print('    Checking conditions for $goal:');

    // Backward: cek setiap kondisi yang diperlukan
    for (var condition in conditions) {
      bool conditionMet = answers[condition] == true;
      print('      - $condition: ${conditionMet ? "✓" : "✗"}');
      if (conditionMet) matchCount++;
    }

    double matchRate = matchCount / totalConditions;
    bool goalVerified = matchRate >= threshold;

    print(
        '    Match rate: ${(matchRate * 100).toStringAsFixed(1)}% (threshold: ${(threshold * 100).toStringAsFixed(0)}%)');

    return goalVerified;
  }

  /// Hitung persentase match
  static double _calculateMatchPercentage(
    List<String> conditions,
    Map<String, bool> answers,
  ) {
    int matchCount = 0;
    for (var condition in conditions) {
      if (answers[condition] == true) matchCount++;
    }
    return matchCount / conditions.length;
  }

  /// Fallback jika tidak ada goal yang tercapai
  static Map<String, dynamic> _findBestMatch(
    Map<String, Map<String, dynamic>> rules,
    Map<String, bool> answers,
  ) {
    String bestType = 'INTJ';
    double bestScore = 0.0;

    for (var entry in rules.entries) {
      List<String> conditions = entry.value['required'] as List<String>;
      double score = _calculateMatchPercentage(conditions, answers);
      if (score > bestScore) {
        bestScore = score;
        bestType = entry.key;
      }
    }

    return {
      'type': bestType,
      'matchPercentage': bestScore,
      'method': 'Fallback (Best Match)'
    };
  }

  // ==================== RIASEC BACKWARD CHAINING ====================

  static Map<String, dynamic> calculateRIASEC(Map<String, bool> answers) {
    final riasecRules = {
      'Realistic': {
        'required': ['R1', 'R2', 'R3', 'R4'],
        'threshold': 0.75,
      },
      'Investigative': {
        'required': ['R5', 'R6', 'R7', 'R8'],
        'threshold': 0.75,
      },
      'Artistic': {
        'required': ['R9', 'R10', 'R11', 'R12'],
        'threshold': 0.75,
      },
      'Social': {
        'required': ['R13', 'R14', 'R15', 'R16'],
        'threshold': 0.75,
      },
      'Enterprising': {
        'required': ['R17', 'R18', 'R19', 'R20'],
        'threshold': 0.75,
      },
      'Conventional': {
        'required': ['R21', 'R22', 'R23', 'R24'],
        'threshold': 0.75,
      },
    };

    print('🔍 Starting RIASEC Backward Chaining...');

    // Backward Chaining
    for (var entry in riasecRules.entries) {
      String goalType = entry.key;
      List<String> requiredConditions = entry.value['required'] as List<String>;
      double threshold = entry.value['threshold'] as double;

      print('  Testing goal: $goalType');

      if (_verifyGoal(goalType, requiredConditions, threshold, answers)) {
        print('  ✅ Goal $goalType verified!');
        return {
          'type': goalType,
          'matchPercentage':
              _calculateMatchPercentage(requiredConditions, answers),
          'method': 'Backward Chaining'
        };
      } else {
        print('  ❌ Goal $goalType rejected');
      }
    }

    print('  ⚠️ No goal verified, using best match');
    return _findBestMatch(riasecRules, answers);
  }

  // ==================== COUNSELING BACKWARD CHAINING ====================

  /// Backward Chaining untuk Counseling
  /// Goal: Cek apakah user memiliki masalah tertentu
  static List<String> calculateCounseling(Map<String, bool> answers) {
    List<String> detectedProblems = [];

    print('🔍 Starting Counseling Backward Chaining...');

    // Goal P1: Apakah user punya Masalah Kedisiplinan?
    print('  Testing goal: P1 (Masalah Kedisiplinan)');
    if (_verifyProblemP1(answers)) {
      print('    ✅ Goal P1 verified');
      detectedProblems.add('P1');
    } else {
      print('    ❌ Goal P1 rejected');
    }

    // Goal P2: Apakah user punya Kesulitan Belajar?
    print('  Testing goal: P2 (Kesulitan Belajar)');
    if (_verifyProblemP2(answers)) {
      print('    ✅ Goal P2 verified');
      detectedProblems.add('P2');
    } else {
      print('    ❌ Goal P2 rejected');
    }

    // Goal P3: Apakah user punya Perilaku Agresif?
    print('  Testing goal: P3 (Perilaku Agresif)');
    if (_verifyProblemP3(answers)) {
      print('    ✅ Goal P3 verified');
      detectedProblems.add('P3');
    } else {
      print('    ❌ Goal P3 rejected');
    }

    // Goal P4: Apakah user ada indikasi Narkoba?
    print('  Testing goal: P4 (Narkoba)');
    if (_verifyProblemP4(answers)) {
      print('    ✅ Goal P4 verified');
      detectedProblems.add('P4');
    } else {
      print('    ❌ Goal P4 rejected');
    }

    // Goal P5: Apakah user punya Gangguan Konsentrasi?
    print('  Testing goal: P5 (Gangguan Konsentrasi)');
    if (_verifyProblemP5(answers)) {
      print('    ✅ Goal P5 verified');
      detectedProblems.add('P5');
    } else {
      print('    ❌ Goal P5 rejected');
    }

    print('  Total problems detected: ${detectedProblems.length}');
    return detectedProblems;
  }

  // Verifikasi kondisi untuk setiap masalah (backward checking)

  static bool _verifyProblemP1(Map<String, bool> answers) {
    // P1: Masalah Kedisiplinan
    // Kondisi: (C1 OR C2) AND (C3 OR C4)
    bool condition1 = (answers['C1'] == true || answers['C2'] == true);
    bool condition2 = (answers['C3'] == true || answers['C4'] == true);
    return condition1 && condition2;
  }

  static bool _verifyProblemP2(Map<String, bool> answers) {
    // P2: Kesulitan Belajar
    // Kondisi: C5 AND C6 AND C7
    return (answers['C5'] == true) &&
        (answers['C6'] == true) &&
        (answers['C7'] == true);
  }

  static bool _verifyProblemP3(Map<String, bool> answers) {
    // P3: Perilaku Agresif
    // Kondisi: (C8 OR C9) AND (C10 OR C11)
    bool condition1 = (answers['C8'] == true || answers['C9'] == true);
    bool condition2 = (answers['C10'] == true || answers['C11'] == true);
    return condition1 && condition2;
  }

  static bool _verifyProblemP4(Map<String, bool> answers) {
    // P4: Indikasi Narkoba
    // Kondisi: C12 OR C13
    return (answers['C12'] == true || answers['C13'] == true);
  }

  static bool _verifyProblemP5(Map<String, bool> answers) {
    // P5: Gangguan Konsentrasi
    // Kondisi: C14 AND C15
    return (answers['C14'] == true) && (answers['C15'] == true);
  }
}
