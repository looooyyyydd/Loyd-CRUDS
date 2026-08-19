<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { api, getToken } from './services/api'

const loggedIn = ref(Boolean(getToken()))
const loading = ref(false)
const saving = ref(false)
const error = ref('')
const search = ref('')
const students = ref([])
const stats = ref({ totalStudents: 0, byCourse: {}, byYearLevel: {} })
const dialog = ref(false)
const courseDialog = ref(false)
const deleteDialog = ref(false)
const editingId = ref(null)
const deletingStudent = ref(null)
const loginForm = reactive({ username: 'admin', password: 'admin123' })
const form = reactive(emptyStudent())
const defaultCourseOptions = [
  { code: 'BSCS', definition: 'Bachelor of Science in Computer Science' },
  { code: 'BSIT', definition: 'Bachelor of Science in Information Technology' },
  { code: 'BSEd', definition: 'Bachelor of Secondary Education' },
  { code: 'BBA', definition: 'Bachelor of Business Administration' },
]
const courseOptions = ref(loadCourseOptions())
const courseForm = reactive({ code: '', definition: '' })
const courseError = ref('')

const headers = [
  { title: 'Student No.', key: 'studentNumber' },
  { title: 'Full Name', key: 'fullName' },
  { title: 'Email', key: 'email' },
  { title: 'Course', key: 'course' },
  { title: 'Year', key: 'yearLevel' },
  { title: 'Actions', key: 'actions', sortable: false, align: 'end' },
]

const courseSummary = computed(() =>
  Object.entries(stats.value.byCourse || {}).sort((a, b) => b[1] - a[1])
)

function emptyStudent() {
  return {
    studentNumber: '',
    firstName: '',
    middleName: '',
    lastName: '',
    email: '',
    course: 'BSCS',
    courseDefinition: 'Bachelor of Science in Computer Science',
    yearLevel: 1,
  }
}

function loadCourseOptions() {
  try {
    const saved = JSON.parse(localStorage.getItem('track2-course-options') || 'null')
    return Array.isArray(saved) && saved.length ? saved : [...defaultCourseOptions]
  } catch {
    return [...defaultCourseOptions]
  }
}

function resetForm() {
  Object.assign(form, emptyStudent())
  editingId.value = null
}

async function login() {
  loading.value = true
  error.value = ''
  try {
    await api.login(loginForm.username, loginForm.password)
    loggedIn.value = true
    await refresh()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

function logout() {
  api.logout()
  loggedIn.value = false
  students.value = []
  stats.value = { totalStudents: 0, byCourse: {}, byYearLevel: {} }
}

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    const [studentData, statData] = await Promise.all([api.listStudents(search.value), api.stats()])
    students.value = studentData
    stats.value = statData
  } catch (e) {
    error.value = e.message
    if (!getToken()) loggedIn.value = false
  } finally {
    loading.value = false
  }
}

function openCreate() {
  resetForm()
  dialog.value = true
}

function openCourseDialog() {
  courseForm.code = ''
  courseForm.definition = ''
  courseError.value = ''
  courseDialog.value = true
}

function saveCourse() {
  const code = courseForm.code.trim().toUpperCase()
  const definition = courseForm.definition.trim()
  if (!code || !definition) {
    courseError.value = 'Course code and definition are required.'
    return
  }
  if (courseOptions.value.some((option) => option.code === code)) {
    courseError.value = 'That course code already exists.'
    return
  }
  courseOptions.value.push({ code, definition })
  localStorage.setItem('track2-course-options', JSON.stringify(courseOptions.value))
  courseDialog.value = false
}

function openEdit(student) {
  editingId.value = student.id
  Object.assign(form, {
    studentNumber: student.studentNumber,
    firstName: student.firstName,
    middleName: student.middleName || '',
    lastName: student.lastName,
    email: student.email,
    course: student.course,
    courseDefinition: student.courseDefinition || '',
    yearLevel: student.yearLevel,
  })
  dialog.value = true
}

async function save() {
  saving.value = true
  error.value = ''
  try {
    const payload = { ...form, yearLevel: Number(form.yearLevel) }
    if (editingId.value) await api.updateStudent(editingId.value, payload)
    else await api.createStudent(payload)
    dialog.value = false
    resetForm()
    await refresh()
  } catch (e) {
    error.value = e.message
  } finally {
    saving.value = false
  }
}

function askDelete(student) {
  deletingStudent.value = student
  deleteDialog.value = true
}

async function confirmDelete() {
  if (!deletingStudent.value) return
  saving.value = true
  try {
    await api.deleteStudent(deletingStudent.value.id)
    deleteDialog.value = false
    deletingStudent.value = null
    await refresh()
  } catch (e) {
    error.value = e.message
  } finally {
    saving.value = false
  }
}

onMounted(() => {
  if (loggedIn.value) refresh()
})
</script>

<template>
  <v-app>
    <v-main class="bg-grey-lighten-4">
      <v-container v-if="!loggedIn" class="fill-height" style="max-width: 480px">
        <v-card class="pa-6 w-100" elevation="4" rounded="xl">
          <v-card-title class="text-h5 font-weight-bold">Track 2 Student CRUD</v-card-title>
          <v-card-subtitle>Spring Boot · Vue · Vuetify · PostgreSQL</v-card-subtitle>
          <v-card-text class="pt-6">
            <v-alert v-if="error" type="error" class="mb-4" variant="tonal">{{ error }}</v-alert>
            <v-form @submit.prevent="login">
              <v-text-field v-model="loginForm.username" label="Username" prepend-inner-icon="mdi-account" />
              <v-text-field v-model="loginForm.password" label="Password" type="password" prepend-inner-icon="mdi-lock" />
              <v-btn block color="primary" size="large" type="submit" :loading="loading">Login</v-btn>
            </v-form>
          </v-card-text>
        </v-card>
      </v-container>

      <template v-else>
        <v-app-bar flat border>
          <v-app-bar-title class="font-weight-bold">Student Management</v-app-bar-title>
          <v-btn prepend-icon="mdi-logout" @click="logout">Logout</v-btn>
        </v-app-bar>

        <v-container class="py-8" style="max-width: 1280px">
          <v-alert v-if="error" type="error" class="mb-4" closable @click:close="error = ''">{{ error }}</v-alert>

          <v-row class="mb-2">
            <v-col cols="12" md="4">
              <v-card rounded="xl" elevation="1" class="pa-5">
                <div class="text-overline">Total Students</div>
                <div class="text-h3 font-weight-bold">{{ stats.totalStudents }}</div>
              </v-card>
            </v-col>
            <v-col cols="12" md="8">
              <v-card rounded="xl" elevation="1" class="pa-5 h-100">
                <div class="text-overline mb-2">Students by Course</div>
                <v-chip v-for="([course, count]) in courseSummary" :key="course" class="me-2 mb-2">
                  {{ course }}: {{ count }}
                </v-chip>
                <span v-if="!courseSummary.length" class="text-medium-emphasis">No data yet</span>
              </v-card>
            </v-col>
          </v-row>

          <v-card rounded="xl" elevation="1">
            <v-card-title class="d-flex flex-wrap ga-3 align-center pa-5">
              <span class="text-h6 font-weight-bold">Students</span>
              <v-spacer />
              <v-text-field
                v-model="search"
                hide-details
                clearable
                label="Search"
                prepend-inner-icon="mdi-magnify"
                style="max-width: 320px"
                @keyup.enter="refresh"
                @click:clear="search = ''; refresh()"
              />
              <v-btn variant="outlined" prepend-icon="mdi-refresh" @click="refresh">Refresh</v-btn>
              <v-btn variant="outlined" prepend-icon="mdi-book-plus" @click="openCourseDialog">Add Course</v-btn>
              <v-btn color="primary" prepend-icon="mdi-plus" @click="openCreate">Add Student</v-btn>
            </v-card-title>

            <v-data-table :headers="headers" :items="students" :loading="loading" item-value="id">
              <template #item.actions="{ item }">
                <v-btn icon="mdi-pencil" variant="text" size="small" @click="openEdit(item)" />
                <v-btn icon="mdi-delete" variant="text" size="small" @click="askDelete(item)" />
              </template>
            </v-data-table>
          </v-card>
        </v-container>
      </template>

      <v-dialog v-model="dialog" max-width="680">
        <v-card rounded="xl">
          <v-card-title class="pa-5">{{ editingId ? 'Edit Student' : 'Add Student' }}</v-card-title>
          <v-card-text>
            <v-row>
              <v-col cols="12" md="6"><v-text-field v-model="form.studentNumber" label="Student Number" /></v-col>
              <v-col cols="12" md="6"><v-text-field v-model="form.email" label="Email" type="email" /></v-col>
              <v-col cols="12" md="4"><v-text-field v-model="form.firstName" label="First Name" /></v-col>
              <v-col cols="12" md="4"><v-text-field v-model="form.middleName" label="Middle Name" /></v-col>
              <v-col cols="12" md="4"><v-text-field v-model="form.lastName" label="Last Name" /></v-col>
              <v-col cols="12" md="4">
                <v-select
                  v-model="form.course"
                  :items="courseOptions"
                  item-title="code"
                  item-value="code"
                  label="Course Code"
                  @update:model-value="form.courseDefinition = courseOptions.find((option) => option.code === form.course)?.definition || ''"
                />
              </v-col>
              <v-col cols="12" md="8"><v-text-field v-model="form.courseDefinition" label="Course Definition" /></v-col>
              <v-col cols="12" md="4">
                <v-select v-model="form.yearLevel" :items="[1, 2, 3, 4]" label="Year Level" />
              </v-col>
            </v-row>
          </v-card-text>
          <v-card-actions class="pa-5 pt-0">
            <v-spacer />
            <v-btn @click="dialog = false">Cancel</v-btn>
            <v-btn color="primary" :loading="saving" @click="save">Save</v-btn>
          </v-card-actions>
        </v-card>
      </v-dialog>

      <v-dialog v-model="courseDialog" max-width="520">
        <v-card rounded="xl">
          <v-card-title class="pa-5">Add Course</v-card-title>
          <v-card-text>
            <v-alert v-if="courseError" type="error" class="mb-4" variant="tonal">{{ courseError }}</v-alert>
            <v-text-field v-model="courseForm.code" label="Course Code" placeholder="BSCS" />
            <v-text-field
              v-model="courseForm.definition"
              label="Course Definition"
              placeholder="Bachelor of Science in Computer Science"
            />
          </v-card-text>
          <v-card-actions class="pa-5 pt-0">
            <v-spacer />
            <v-btn @click="courseDialog = false">Cancel</v-btn>
            <v-btn color="primary" @click="saveCourse">Add Course</v-btn>
          </v-card-actions>
        </v-card>
      </v-dialog>

      <v-dialog v-model="deleteDialog" max-width="460">
        <v-card rounded="xl">
          <v-card-title class="pa-5">Delete Student?</v-card-title>
          <v-card-text>
            This will permanently remove <strong>{{ deletingStudent?.fullName }}</strong>.
          </v-card-text>
          <v-card-actions class="pa-5 pt-0">
            <v-spacer />
            <v-btn @click="deleteDialog = false">Cancel</v-btn>
            <v-btn color="error" :loading="saving" @click="confirmDelete">Delete</v-btn>
          </v-card-actions>
        </v-card>
      </v-dialog>
    </v-main>
  </v-app>
</template>
