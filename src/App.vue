<script setup>
import { ref, reactive } from 'vue'
import { useTokenQuery } from './composables/useTokenQuery.js'
import { useHistory } from './composables/useHistory.js'
import { theme, effectiveTheme, setTheme } from './composables/useTheme.js'
import { t, locale, setLocale } from './composables/useI18n.js'
import PasteDetector from './components/PasteDetector.vue'
import QueryForm from './components/QueryForm.vue'
import UsageResult from './components/UsageResult.vue'
import HistoryList from './components/HistoryList.vue'
import SettingsPanel from './components/SettingsPanel.vue'

const { loading, error, result, query } = useTokenQuery()
const { addRecord } = useHistory()

const formData = reactive({ url: '', token: '', rate: 500000 })
const defaultRate = ref(500000)

function handleDetected(parsed) {
  if (parsed.url) formData.url = parsed.url
  if (parsed.token) formData.token = parsed.token
  if (parsed.rate) formData.rate = parsed.rate
}

async function handleSubmit(data) {
  const rate = data.rate || defaultRate.value
  await query(data.url, data.token, rate)
  if (result.value) {
    addRecord({
      url: data.url,
      token: data.token,
      tokenName: result.value.tokenName,
      usagePercent: result.value.usagePercent,
      grantedUsd: result.value.grantedUsd,
      usedUsd: result.value.usedUsd,
      availableUsd: result.value.availableUsd,
      rate
    })
  }
}

function handleRequery(data) {
  if (data.url) formData.url = data.url
  if (data.token) formData.token = data.token
  if (data.rate) formData.rate = data.rate
  handleSubmit({ ...formData })
}

function cycleTheme() {
  const modes = ['auto', 'light', 'dark']
  const idx = modes.indexOf(theme.value)
  setTheme(modes[(idx + 1) % 3])
}

function toggleLocale() {
  setLocale(locale.value === 'zh-CN' ? 'en' : 'zh-CN')
}
</script>

<template>
  <div class="min-h-screen bg-slate-50 dark:bg-slate-950 text-slate-900 dark:text-slate-100">
    <div class="max-w-7xl mx-auto px-4 py-10 space-y-6">
      <!-- Header -->
      <header class="text-center mb-2 relative">
        <div class="absolute right-0 top-0 flex items-center gap-2">
          <button @click="toggleLocale" class="px-2 py-1 text-sm rounded-lg bg-white/10 dark:bg-slate-700 hover:bg-white/20 dark:hover:bg-slate-600 text-slate-700 dark:text-slate-300 transition-colors">
            {{ locale === 'zh-CN' ? 'EN' : '中' }}
          </button>
          <button @click="cycleTheme" class="p-1.5 rounded-lg bg-white/10 dark:bg-slate-700 hover:bg-white/20 dark:hover:bg-slate-600 text-slate-700 dark:text-slate-300 transition-colors" :title="t('theme.' + theme)">
            <svg v-if="theme === 'light'" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 3v1m0 16v1m9-9h-1M4 12H3m15.364 6.364l-.707-.707M6.343 6.343l-.707-.707m12.728 0l-.707.707M6.343 17.657l-.707.707M16 12a4 4 0 11-8 0 4 4 0 018 0z"/></svg>
            <svg v-else-if="theme === 'dark'" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M20.354 15.354A9 9 0 018.646 3.646 9.003 9.003 0 0012 21a9.003 9.003 0 008.354-5.646z"/></svg>
            <svg v-else class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.75 17L9 20l-1 1h8l-1-1-.75-3M3 13h18M5 17h14a2 2 0 002-2V5a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"/></svg>
          </button>
        </div>
        <h1 class="text-3xl font-bold tracking-tight bg-gradient-to-r from-indigo-400 to-cyan-400 bg-clip-text text-transparent">
          {{ t('header.title') }}
        </h1>
        <p class="text-sm text-slate-500 mt-1">{{ t('header.subtitle') }} · 1$ = {{ formData.rate.toLocaleString() }} quota</p>
      </header>

      <!-- Two-column layout on lg screens (2:3 ratio) -->
      <div class="lg:grid lg:grid-cols-5 lg:gap-6">
        <!-- Left column: input -->
        <div class="lg:col-span-2 space-y-6">
          <PasteDetector @detected="handleDetected" />
          <QueryForm
            :model-value="formData"
            :loading="loading"
            @submit="handleSubmit"
          />
          <div
            v-if="error"
            class="bg-red-500/10 border border-red-500/30 rounded-xl p-4 text-sm text-red-400 whitespace-pre-line"
          >
            {{ error }}
          </div>
        </div>

        <!-- Right column: result -->
        <div class="lg:col-span-3 mt-6 lg:mt-0 lg:sticky lg:top-6 lg:self-start">
          <Transition
            enter-active-class="transition-all duration-500 ease-out"
            enter-from-class="opacity-0 translate-y-4"
            enter-to-class="opacity-100 translate-y-0"
          >
            <UsageResult v-if="result" :result="result" />
          </Transition>
          <div
            v-if="!result"
            class="hidden lg:flex items-center justify-center rounded-xl border-2 border-dashed border-slate-200 dark:border-slate-700 bg-white/50 dark:bg-slate-800/50 min-h-[320px]"
          >
            <p class="text-slate-400 dark:text-slate-500 text-sm">{{ t('layout.resultPlaceholder') }}</p>
          </div>
        </div>
      </div>

      <!-- Full-width bottom: History + Settings -->
      <HistoryList @requery="handleRequery" />
      <SettingsPanel v-model:default-rate="defaultRate" />
    </div>
  </div>
</template>
