<script setup>
import { ref } from 'vue'
import { useHistory } from '../composables/useHistory.js'
import { clearAll as clearStorage } from '../composables/useStorage.js'
import { t } from '../composables/useI18n.js'

const isOpen = ref(false)
const { exportData, importData, clearAll: clearHistory } = useHistory()
const confirmClear = ref(false)
const defaultRate = defineModel('defaultRate', { type: Number, default: 500000 })
const fileInput = ref(null)

function handleExport() {
  const data = exportData()
  const blob = new Blob([data], { type: 'application/json' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = `token-checker-history-${new Date().toISOString().slice(0, 10)}.json`
  a.click()
  URL.revokeObjectURL(url)
}

function handleImport(event) {
  const file = event.target.files[0]
  if (!file) return
  const reader = new FileReader()
  reader.onload = (e) => {
    try {
      importData(e.target.result)
    } catch (err) {
      alert(t('settings.importFailed') + ': ' + err.message)
    }
  }
  reader.readAsText(file)
  event.target.value = ''
}

function handleClearAll() {
  if (!confirmClear.value) {
    confirmClear.value = true
    return
  }
  clearHistory()
  clearStorage()
  confirmClear.value = false
}
</script>

<template>
  <section>
    <!-- Toggle Button -->
    <button
      class="flex items-center gap-2 text-sm text-slate-600 dark:text-slate-400 hover:text-slate-800 dark:hover:text-slate-200 transition-colors mb-3"
      @click="isOpen = !isOpen"
    >
      <svg
        class="w-4 h-4 transition-transform duration-300"
        :class="{ 'rotate-90': isOpen }"
        fill="none"
        stroke="currentColor"
        viewBox="0 0 24 24"
      >
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
      </svg>
      {{ t('settings.title') }}
    </button>

    <!-- Collapsible Content -->
    <Transition
      enter-active-class="transition-all duration-300 ease-out"
      enter-from-class="opacity-0 max-h-0 overflow-hidden"
      enter-to-class="opacity-100 max-h-96"
      leave-active-class="transition-all duration-200 ease-in"
      leave-from-class="opacity-100 max-h-96"
      leave-to-class="opacity-0 max-h-0 overflow-hidden"
    >
      <div v-show="isOpen" class="space-y-4 pl-6">
        <!-- Default Rate -->
        <div>
          <label class="block text-sm text-slate-600 dark:text-slate-400 mb-1">{{ t('settings.defaultRate') }}</label>
          <input
            v-model.number="defaultRate"
            type="number"
            min="1"
            class="w-full px-3 py-2 bg-white dark:bg-slate-800 border border-slate-300 dark:border-slate-700 rounded-lg text-sm text-slate-800 dark:text-slate-200 focus:outline-none focus:border-slate-400 dark:focus:border-slate-500 transition-colors"
            placeholder="500000"
          />
        </div>

        <!-- Data Management -->
        <div>
          <p class="text-sm text-slate-600 dark:text-slate-400 mb-2">{{ t('settings.dataManagement') }}</p>
          <div class="flex flex-wrap gap-2">
            <button
              class="px-4 py-2 bg-slate-200 dark:bg-slate-700 hover:bg-slate-300 dark:hover:bg-slate-600 rounded-lg text-sm text-slate-700 dark:text-slate-300 transition-colors"
              @click="handleExport"
            >{{ t('settings.export') }}</button>
            <button
              class="px-4 py-2 bg-slate-200 dark:bg-slate-700 hover:bg-slate-300 dark:hover:bg-slate-600 rounded-lg text-sm text-slate-700 dark:text-slate-300 transition-colors"
              @click="fileInput?.click()"
            >{{ t('settings.import') }}</button>
            <input
              ref="fileInput"
              type="file"
              accept=".json"
              class="hidden"
              @change="handleImport"
            />
            <button
              :class="confirmClear
                ? 'bg-red-600 hover:bg-red-700 text-white'
                : 'bg-red-600/20 hover:bg-red-600/40 text-red-400'"
              class="px-4 py-2 rounded-lg text-sm transition-colors"
              @click="handleClearAll"
            >{{ confirmClear ? t('settings.confirmClear') : t('settings.clearAll') }}</button>
          </div>
        </div>

        <!-- CORS Notice -->
        <div class="bg-amber-500/10 border border-amber-500/20 rounded-lg p-3 text-sm text-amber-700 dark:text-amber-300">
          <p>
            <strong>{{ t('settings.corsNotice') }}：</strong>{{ t('settings.corsMessage') }}
          </p>
        </div>
      </div>
    </Transition>
  </section>
</template>
