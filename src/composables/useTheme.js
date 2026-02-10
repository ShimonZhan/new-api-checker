import { ref, computed, watchEffect } from 'vue'

const STORAGE_KEY = 'theme-preference'

const stored = localStorage.getItem(STORAGE_KEY)
const theme = ref(stored || 'auto')

const mediaQuery = window.matchMedia('(prefers-color-scheme: dark)')
const systemTheme = ref(mediaQuery.matches ? 'dark' : 'light')

mediaQuery.addEventListener('change', (e) => {
  systemTheme.value = e.matches ? 'dark' : 'light'
})

const effectiveTheme = computed(() => {
  return theme.value === 'auto' ? systemTheme.value : theme.value
})

watchEffect(() => {
  const el = document.documentElement
  if (effectiveTheme.value === 'dark') {
    el.classList.add('dark')
    el.classList.remove('light')
  } else {
    el.classList.add('light')
    el.classList.remove('dark')
  }
})

function setTheme(value) {
  theme.value = value
  localStorage.setItem(STORAGE_KEY, value)
}

export { theme, effectiveTheme, setTheme }
