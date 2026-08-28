const API_BASE = import.meta.env.VITE_API_BASE_URL || ''

export function getToken() {
  return sessionStorage.getItem('track2_token')
}

export function setToken(token) {
  if (token) sessionStorage.setItem('track2_token', token)
  else sessionStorage.removeItem('track2_token')
}

async function request(path, options = {}) {
  const headers = new Headers(options.headers || {})
  if (options.body) headers.set('Content-Type', 'application/json')
  const token = path === '/api/auth/login' ? null : getToken()
  if (token) headers.set('Authorization', `Bearer ${token}`)

  const response = await fetch(`${API_BASE}${path}`, { ...options, headers })
  if ((response.status === 401 || response.status === 403) && path !== '/api/auth/login') {
    setToken(null)
  }
  if (!response.ok) {
    let message = `Request failed (${response.status})`
    try {
      const payload = await response.json()
      message = payload.error || Object.values(payload.fields || {}).join(', ') || message
    } catch (_) {
      // Keep default message.
    }
    if (path === '/api/auth/login' && response.status === 403) {
      message = 'Login was rejected. Restart the backend and use the configured admin credentials.'
    }
    throw new Error(message)
  }
  if (response.status === 204) return null
  return response.json()
}

export const api = {
  async login(username, password) {
    setToken(null)
    const result = await request('/api/auth/login', {
      method: 'POST',
      body: JSON.stringify({ username, password }),
    })
    setToken(result.token)
    return result
  },
  logout() {
    setToken(null)
  },
  listStudents(q = '') {
    const query = q.trim() ? `?q=${encodeURIComponent(q.trim())}` : ''
    return request(`/api/students${query}`)
  },
  stats() {
    return request('/api/students/stats')
  },
  listCourses() {
    return request('/api/courses')
  },
  createCourse(course) {
    return request('/api/courses', { method: 'POST', body: JSON.stringify(course) })
  },
  listEnrollments() {
    return request('/api/enrollments')
  },
  createEnrollment(enrollment) {
    return request('/api/enrollments', { method: 'POST', body: JSON.stringify(enrollment) })
  },
  createStudent(student) {
    return request('/api/students', { method: 'POST', body: JSON.stringify(student) })
  },
  updateStudent(id, student) {
    return request(`/api/students/${id}`, { method: 'PUT', body: JSON.stringify(student) })
  },
  deleteStudent(id) {
    return request(`/api/students/${id}`, { method: 'DELETE' })
  },
}
