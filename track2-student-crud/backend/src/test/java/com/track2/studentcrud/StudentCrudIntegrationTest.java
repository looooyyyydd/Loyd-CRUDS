package com.track2.studentcrud;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.track2.studentcrud.student.StudentRepository;

@SpringBootTest
@AutoConfigureMockMvc
class StudentCrudIntegrationTest {
    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired StudentRepository repository;

    @BeforeEach
    void clean() {
        repository.deleteAll();
    }

    @Test
    void loginAndCrudFlowWorks() throws Exception {
        String loginBody = """
                {"username":"admin","password":"admin123"}
                """;
        String loginJson = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andReturn().getResponse().getContentAsString();
        JsonNode login = objectMapper.readTree(loginJson);
        String auth = "Bearer " + login.get("token").asText();

        String createBody = """
                {
                  "studentNumber":"2026-0001",
                  "firstName":"Ana",
                  "middleName":"M.",
                  "lastName":"Santos",
                  "email":"ana@example.com",
                  "course":"BSCS",
                  "courseDefinition":"Bachelor of Science in Computer Science",
                  "yearLevel":3
                }
                """;

        String createdJson = mockMvc.perform(post("/api/students")
                        .header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(createBody))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.fullName").value("Ana M. Santos"))
                .andReturn().getResponse().getContentAsString();
        long id = objectMapper.readTree(createdJson).get("id").asLong();

        mockMvc.perform(get("/api/students").header("Authorization", auth))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].studentNumber").value("2026-0001"));

        String updateBody = createBody.replace("Ana", "Andrea").replace("ana@example.com", "andrea@example.com");
        mockMvc.perform(put("/api/students/{id}", id)
                        .header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(updateBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.firstName").value("Andrea"));

        mockMvc.perform(delete("/api/students/{id}", id).header("Authorization", auth))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/students/{id}", id).header("Authorization", auth))
                .andExpect(status().isNotFound());
    }

    @Test
    void courseCatalogApiWorks() throws Exception {
        String loginBody = """
                {"username":"admin","password":"admin123"}
                """;
        String loginJson = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andReturn().getResponse().getContentAsString();
        String auth = "Bearer " + objectMapper.readTree(loginJson).get("token").asText();

        String courseBody = """
                {
                  "code":"BSCS",
                  "definition":"Bachelor of Science in Computer Science"
                }
                """;

        mockMvc.perform(post("/api/courses")
                        .header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(courseBody))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.code").value("BSCS"))
                .andExpect(jsonPath("$.definition").value("Bachelor of Science in Computer Science"));

        mockMvc.perform(get("/api/courses").header("Authorization", auth))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].code").value("BSCS"));
    }

    @Test
    void enrollmentApiWorks() throws Exception {
        String loginBody = """
                {"username":"admin","password":"admin123"}
                """;
        String loginJson = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andReturn().getResponse().getContentAsString();
        String auth = "Bearer " + objectMapper.readTree(loginJson).get("token").asText();

        String studentBody = """
                {
                  "studentNumber":"2026-0002",
                  "firstName":"Juan",
                  "lastName":"Dela Cruz",
                  "email":"juan@example.com",
                  "course":"BSCS",
                  "courseDefinition":"Bachelor of Science in Computer Science",
                  "yearLevel":1
                }
                """;

        String studentJson = mockMvc.perform(post("/api/students")
                        .header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(studentBody))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        Long studentId = objectMapper.readTree(studentJson).get("id").asLong();

        String courseBody = """
                {
                  "code":"BSCS",
                  "definition":"Bachelor of Science in Computer Science"
                }
                """;
        mockMvc.perform(post("/api/courses")
                        .header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(courseBody))
                .andExpect(status().isCreated());

        String enrollmentBody = """
                {
                  "sy":"2026-2027",
                  "sem":"1st Sem",
                  "status":"Active",
                  "studentId":%d,
                  "courseCode":"BSCS"
                }
                """.formatted(studentId);

        mockMvc.perform(post("/api/enrollments")
                        .header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(enrollmentBody))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.sy").value("2026-2027"))
                .andExpect(jsonPath("$.sem").value("1st Sem"))
                .andExpect(jsonPath("$.status").value("Active"))
                .andExpect(jsonPath("$.studentId").value(studentId.intValue()))
                .andExpect(jsonPath("$.courseCode").value("BSCS"));

        mockMvc.perform(get("/api/enrollments").header("Authorization", auth))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].sy").value("2026-2027"));
    }
}
