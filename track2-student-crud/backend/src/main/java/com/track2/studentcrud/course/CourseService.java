package com.track2.studentcrud.course;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.track2.studentcrud.common.ConflictException;

@Service
@Transactional
public class CourseService {
    private final CourseRepository repository;

    public CourseService(CourseRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public List<CourseResponse> list() {
        return repository.findAllByOrderByCodeAsc().stream().map(CourseResponse::from).toList();
    }

    public CourseResponse create(CourseRequest request) {
        String code = request.code().trim().toUpperCase();
        String definition = request.definition().trim();
        if (repository.existsByCodeIgnoreCase(code)) {
            throw new ConflictException("Course code already exists");
        }

        Course course = new Course();
        course.setCode(code);
        course.setDefinition(definition);
        return CourseResponse.from(repository.save(course));
    }
}
