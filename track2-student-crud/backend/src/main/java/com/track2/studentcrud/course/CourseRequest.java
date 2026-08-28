package com.track2.studentcrud.course;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record CourseRequest(
        @NotBlank @Size(max = 30) String code,
        @NotBlank @Size(max = 200) String definition) {
}
