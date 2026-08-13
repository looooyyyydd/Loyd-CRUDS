package com.track2.studentcrud.student;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface StudentRepository extends JpaRepository<Student, Long> {
    boolean existsByStudentNumberIgnoreCase(String studentNumber);
    boolean existsByEmailIgnoreCase(String email);
    boolean existsByStudentNumberIgnoreCaseAndIdNot(String studentNumber, Long id);
    boolean existsByEmailIgnoreCaseAndIdNot(String email, Long id);

    List<Student> findByStudentNumberContainingIgnoreCaseOrFirstNameContainingIgnoreCaseOrMiddleNameContainingIgnoreCaseOrLastNameContainingIgnoreCaseOrEmailContainingIgnoreCaseOrCourseContainingIgnoreCaseOrderByLastNameAscFirstNameAsc(
            String studentNumber,
            String firstName,
            String middleName,
            String lastName,
            String email,
            String course);
}
