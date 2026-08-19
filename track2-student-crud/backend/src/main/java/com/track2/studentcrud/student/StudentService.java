package com.track2.studentcrud.student;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.track2.studentcrud.common.ConflictException;
import com.track2.studentcrud.common.NotFoundException;

@Service
@Transactional
public class StudentService {
    private final StudentRepository repository;

    public StudentService(StudentRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<StudentResponse> list(String query) {
        List<Student> students;
        if (query == null || query.isBlank()) {
            students = repository.findAll(Sort.by(Sort.Order.asc("lastName"), Sort.Order.asc("firstName")));
        } else {
            String q = query.trim();
            students = repository.findByStudentNumberContainingIgnoreCaseOrFirstNameContainingIgnoreCaseOrMiddleNameContainingIgnoreCaseOrLastNameContainingIgnoreCaseOrEmailContainingIgnoreCaseOrCourseContainingIgnoreCaseOrderByLastNameAscFirstNameAsc(
                    q, q, q, q, q, q);
        }
        return students.stream().map(StudentResponse::from).toList();
    }

    @Transactional(readOnly = true)
    public StudentResponse get(Long id) {
        return StudentResponse.from(findEntity(id));
    }

    public StudentResponse create(StudentRequest request) {
        validateUnique(request, null);
        Student student = new Student();
        apply(student, request);
        return StudentResponse.from(repository.save(student));
    }

    public StudentResponse update(Long id, StudentRequest request) {
        Student student = findEntity(id);
        validateUnique(request, id);
        apply(student, request);
        return StudentResponse.from(repository.save(student));
    }

    public void delete(Long id) {
        Student student = findEntity(id);
        repository.delete(student);
    }

    @Transactional(readOnly = true)
    public StudentStats stats() {
        List<Student> students = repository.findAll();
        Map<String, Long> byCourse = students.stream()
                .collect(Collectors.groupingBy(Student::getCourse, LinkedHashMap::new, Collectors.counting()));
        Map<Integer, Long> byYear = students.stream()
                .collect(Collectors.groupingBy(Student::getYearLevel, LinkedHashMap::new, Collectors.counting()));
        return new StudentStats(students.size(), byCourse, byYear);
    }

    private Student findEntity(Long id) {
        return repository.findById(id).orElseThrow(() -> new NotFoundException("Student not found: " + id));
    }

    private void validateUnique(StudentRequest request, Long currentId) {
        String studentNumber = request.studentNumber().trim();
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        boolean studentNumberExists = currentId == null
                ? repository.existsByStudentNumberIgnoreCase(studentNumber)
                : repository.existsByStudentNumberIgnoreCaseAndIdNot(studentNumber, currentId);
        if (studentNumberExists) {
            throw new ConflictException("Student number already exists");
        }
        boolean emailExists = currentId == null
                ? repository.existsByEmailIgnoreCase(email)
                : repository.existsByEmailIgnoreCaseAndIdNot(email, currentId);
        if (emailExists) {
            throw new ConflictException("Email already exists");
        }
    }

    private void apply(Student student, StudentRequest request) {
        student.setStudentNumber(request.studentNumber().trim());
        student.setFirstName(request.firstName().trim());
        student.setMiddleName(normalizeOptional(request.middleName()));
        student.setLastName(request.lastName().trim());
        student.setEmail(request.email().trim().toLowerCase(Locale.ROOT));
        student.setCourse(request.course().trim());
        student.setCourseDefinition(request.courseDefinition().trim());
        student.setYearLevel(request.yearLevel());
    }

    private String normalizeOptional(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
