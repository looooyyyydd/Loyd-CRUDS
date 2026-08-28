package com.track2.studentcrud.enrollment;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface EnrollmentRepository extends JpaRepository<Enrollment, Long> {
    boolean existsBySyIgnoreCaseAndSemIgnoreCaseAndStudentIdAndCourseCodeIgnoreCase(String sy, String sem, Long studentId, String courseCode);
    List<Enrollment> findAllByOrderBySyAscSemAsc();
}
