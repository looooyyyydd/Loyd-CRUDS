package com.track2.studentcrud.enrollment;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record EnrollmentRequest(
        @NotBlank @Size(max = 20) String sy,
        @NotBlank @Size(max = 20) String sem,
        @NotBlank @Size(max = 20) String status,
        @NotNull Long studentId,
        @NotBlank @Size(max = 30) String courseCode) {
}
