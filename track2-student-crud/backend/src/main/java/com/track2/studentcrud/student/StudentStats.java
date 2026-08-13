package com.track2.studentcrud.student;

import java.util.Map;

public record StudentStats(long totalStudents, Map<String, Long> byCourse, Map<Integer, Long> byYearLevel) {
}
