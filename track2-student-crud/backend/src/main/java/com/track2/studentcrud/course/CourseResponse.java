package com.track2.studentcrud.course;

import java.time.Instant;

public record CourseResponse(Long id, String code, String definition, Instant createdAt, Instant updatedAt) {
    static CourseResponse from(Course course) {
        return new CourseResponse(
                course.getId(),
                course.getCode(),
                course.getDefinition(),
                course.getCreatedAt(),
                course.getUpdatedAt());
    }
}
