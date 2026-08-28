package com.track2.studentcrud.enrollment;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.track2.studentcrud.common.ConflictException;
import com.track2.studentcrud.common.NotFoundException;
import com.track2.studentcrud.course.CourseRepository;
import com.track2.studentcrud.student.StudentRepository;

@Service
@Transactional
public class EnrollmentService {
    private final EnrollmentRepository repository;
    private final StudentRepository studentRepository;
    private final CourseRepository courseRepository;

    public EnrollmentService(EnrollmentRepository repository, StudentRepository studentRepository, CourseRepository courseRepository) {
        this.repository = repository;
        this.studentRepository = studentRepository;
        this.courseRepository = courseRepository;
    }

    @Transactional(readOnly = true)
    public List<EnrollmentResponse> list() {
        return repository.findAllByOrderBySyAscSemAsc().stream().map(EnrollmentResponse::from).toList();
    }

    public EnrollmentResponse create(EnrollmentRequest request) {
        String sy = request.sy().trim();
        String sem = request.sem().trim();
        String status = request.status().trim();
        Long studentId = request.studentId();
        String courseCode = request.courseCode().trim().toUpperCase();

        if (!studentRepository.existsById(studentId)) {
            throw new NotFoundException("Student not found: " + studentId);
        }
        if (!courseRepository.existsByCodeIgnoreCase(courseCode)) {
            throw new NotFoundException("Course not found: " + courseCode);
        }
        if (repository.existsBySyIgnoreCaseAndSemIgnoreCaseAndStudentIdAndCourseCodeIgnoreCase(sy, sem, studentId, courseCode)) {
            throw new ConflictException("Enrollment already exists for this SY, semester, student, and course");
        }

        Enrollment enrollment = new Enrollment();
        enrollment.setSy(sy);
        enrollment.setSem(sem);
        enrollment.setStatus(status);
        enrollment.setStudentId(studentId);
        enrollment.setCourseCode(courseCode);
        return EnrollmentResponse.from(repository.save(enrollment));
    }
}
