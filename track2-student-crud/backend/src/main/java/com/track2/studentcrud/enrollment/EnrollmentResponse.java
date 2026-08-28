package com.track2.studentcrud.enrollment;

import java.time.Instant;

public record EnrollmentResponse(Long id, String sy, String sem, String status, Long studentId, String courseCode, Instant createdAt, Instant updatedAt) {
    static EnrollmentResponse from(Enrollment enrollment) {
        return new EnrollmentResponse(
                enrollment.getId(),
                enrollment.getSy(),
                enrollment.getSem(),
                enrollment.getStatus(),
                enrollment.getStudentId(),
                enrollment.getCourseCode(),
                enrollment.getCreatedAt(),
                enrollment.getUpdatedAt());
    }
}
