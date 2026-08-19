package com.track2.studentcrud.student;

import java.time.Instant;

public record StudentResponse(
        Long id,
        String studentNumber,
        String firstName,
        String middleName,
        String lastName,
        String fullName,
        String email,
        String course,
        String courseDefinition,
        Integer yearLevel,
        Instant createdAt,
        Instant updatedAt) {

    static StudentResponse from(Student student) {
        String middle = student.getMiddleName() == null || student.getMiddleName().isBlank()
                ? ""
                : " " + student.getMiddleName().trim();
        String fullName = student.getFirstName() + middle + " " + student.getLastName();
        return new StudentResponse(
                student.getId(),
                student.getStudentNumber(),
                student.getFirstName(),
                student.getMiddleName(),
                student.getLastName(),
                fullName,
                student.getEmail(),
                student.getCourse(),
                student.getCourseDefinition(),
                student.getYearLevel(),
                student.getCreatedAt(),
                student.getUpdatedAt());
    }
}
