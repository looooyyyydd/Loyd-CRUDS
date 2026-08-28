package com.track2.studentcrud.course;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

@Configuration
@Profile("local")
public class CourseDataInitializer {
    @Bean
    CommandLineRunner seedDefaultCourses(CourseRepository repository) {
        return args -> {
            addIfMissing(repository, "BSCS", "Bachelor of Science in Computer Science");
            addIfMissing(repository, "BSIT", "Bachelor of Science in Information Technology");
            addIfMissing(repository, "BSEd", "Bachelor of Secondary Education");
            addIfMissing(repository, "BBA", "Bachelor of Business Administration");
        };
    }

    private void addIfMissing(CourseRepository repository, String code, String definition) {
        if (!repository.existsByCodeIgnoreCase(code)) {
            Course course = new Course();
            course.setCode(code);
            course.setDefinition(definition);
            repository.save(course);
        }
    }
}
