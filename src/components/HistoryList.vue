<script setup>
import { useHistory } from '../composables/useHistory.js'
import { t, locale } from '../composables/useI18n.js'
import UsageBar from './UsageBar.vue'

const { records, removeRecord, clearAll } = useHistory()
const emit = defineEmits(['requery'])

function handleRequery(record) {
  emit('requery', { url: record.url, token: record.rawToken, rate: record.rate })
}

function formatTime(timestamp) {
  return new Date(timestamp).toLocaleString(locale.value === 'en' ? 'en-US' : 'zh-CN')
}
</script>

<template>
  <section>
    <!-- Header -->
    <div class="flex items-center justify-between mb-3">
      <div class="flex items-center gap-2">
        <h2 class="text-lg font-semibold text-slate-900 dark:text-slate-100">{{ t('history.title') }}</h2>
        <span
          v-if="records.length"
          class="px-2 py-0.5 bg-slate-200 dark:bg-slate-700 rounded-full text-xs text-slate-600 dark:text-slate-400"
        >{{ records.length }}</span>
      </div>
      <button
        v-if="records.length"
        class="text-xs text-slate-500 hover:text-red-400 transition-colors"
        @click="clearAll"
      >{{ t('history.clear') }}</button>
    </div>

    <!-- Empty State -->
    <div
      v-if="!records.length"
      class="text-center py-10 text-slate-500"
    >
      <svg class="w-10 h-10 mx-auto mb-2 opacity-40" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
      </svg>
      <p class="text-sm">{{ t('history.empty') }}</p>
    </div>

    <!-- Record List -->
    <div v-else class="space-y-2">
      <div
        v-for="record in records"
        :key="record.id"
        class="bg-slate-200/50 dark:bg-slate-800/50 rounded-lg p-3 hover:bg-slate-200/80 dark:hover:bg-slate-700/50 transition-colors"
      >
        <div class="flex items-center gap-3">
          <!-- Left: info -->
          <div class="flex-1 min-w-0">
            <p class="text-xs text-slate-500">{{ formatTime(record.timestamp) }}</p>
            <p class="text-sm text-slate-800 dark:text-slate-200 truncate">{{ record.tokenName }}</p>
            <p class="text-xs text-slate-500 truncate">{{ record.url }}</p>
          </div>

          <!-- Middle: usage -->
          <div class="w-28 shrink-0">
            <UsageBar :percent="record.usagePercent" />
          </div>

          <!-- Right: actions -->
          <div class="flex items-center gap-1 shrink-0">
            <button
              class="px-2.5 py-1 bg-slate-200 dark:bg-slate-700 hover:bg-slate-300 dark:hover:bg-slate-600 rounded text-xs text-slate-700 dark:text-slate-300 transition-colors"
              @click="handleRequery(record)"
            >{{ t('history.requery') }}</button>
            <button
              class="p-1 text-slate-500 hover:text-red-400 transition-colors"
              @click="removeRecord(record.id)"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
              </svg>
            </button>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>
