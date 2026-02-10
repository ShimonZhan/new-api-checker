import { ref, computed } from 'vue'
import zhCN from '../i18n/zh-CN.js'
import en from '../i18n/en.js'

const messages = { 'zh-CN': zhCN, 'en': en }
const availableLocales = ['zh-CN', 'en']

function getDefaultLocale() {
  try {
    const saved = localStorage.getItem('i18n-locale')
    if (saved && availableLocales.includes(saved)) return saved
  } catch {}
  const nav = navigator.language
  if (nav && availableLocales.includes(nav)) return nav
  return 'zh-CN'
}

const locale = ref(getDefaultLocale())

function t(key) {
  const msg = messages[locale.value] || messages['zh-CN']
  const keys = key.split('.')
  let result = msg
  for (const k of keys) {
    if (result == null || typeof result !== 'object') return key
    result = result[k]
  }
  return result != null ? result : key
}

function setLocale(lang) {
  if (availableLocales.includes(lang)) {
    locale.value = lang
    try {
      localStorage.setItem('i18n-locale', lang)
    } catch {}
  }
}

export { locale, t, setLocale, availableLocales }
