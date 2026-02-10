<script setup>
import { ref, computed } from 'vue'
import { t, locale } from '../composables/useI18n.js'
import UsageBar from './UsageBar.vue'

const props = defineProps({
  result: { type: Object, required: true }
})

const showRawJson = ref(false)

function formatUsd(value) {
  return parseFloat(value).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}

const statusTag = computed(() => {
  if (props.result.unlimitedQuota) return { text: t('result.unlimited'), cls: 'bg-emerald-500/20 text-emerald-400' }
  if (props.result.usagePercent > 90) return { text: t('result.quotaLow'), cls: 'bg-red-500/20 text-red-400' }
  if (props.result.usagePercent > 70) return { text: t('result.quotaWarning'), cls: 'bg-yellow-500/20 text-yellow-400' }
  return { text: t('result.quotaSufficient'), cls: 'bg-emerald-500/20 text-emerald-400' }
})

const formattedExpiry = computed(() => {
  if (!props.result.expiresAt) return t('result.neverExpire')
  const ts = props.result.expiresAt < 1e12 ? props.result.expiresAt * 1000 : props.result.expiresAt
  return new Date(ts).toLocaleString(locale.value === 'en' ? 'en-US' : 'zh-CN')
})
</script>

<template>
  <div class="bg-white dark:bg-slate-800 rounded-2xl p-6 shadow-lg shadow-black/10 dark:shadow-black/20">
    <!-- Header -->
    <div class="flex items-center justify-between mb-4">
      <h3 class="text-lg font-semibold text-slate-900 dark:text-slate-100">{{ result.tokenName }}</h3>
      <span
        :class="statusTag.cls"
        class="px-2.5 py-0.5 rounded-full text-xs font-medium"
      >{{ statusTag.text }}</span>
    </div>

    <!-- Usage Bar -->
    <div v-if="!result.unlimitedQuota" class="mb-5">
      <UsageBar :percent="result.usagePercent" />
    </div>

    <!-- Stats -->
    <div class="flex flex-col sm:flex-row sm:justify-between gap-4 mb-5">
      <div class="flex items-center justify-between sm:block">
        <p class="text-sm text-slate-500">{{ t('result.totalQuota') }}</p>
        <p class="text-xl sm:text-2xl font-bold text-slate-900 dark:text-slate-100 font-mono sm:mt-1">
          {{ result.unlimitedQuota ? '∞' : '$' + formatUsd(result.grantedUsd) }}
        </p>
      </div>
      <div class="flex items-center justify-between sm:block">
        <p class="text-sm text-slate-500">{{ t('result.used') }}</p>
        <p class="text-xl sm:text-2xl font-bold text-slate-900 dark:text-slate-100 font-mono sm:mt-1">${{ formatUsd(result.usedUsd) }}</p>
      </div>
      <div class="flex items-center justify-between sm:block">
        <p class="text-sm text-slate-500">{{ t('result.remaining') }}</p>
        <p class="text-xl sm:text-2xl font-bold text-slate-900 dark:text-slate-100 font-mono sm:mt-1">
          {{ result.unlimitedQuota ? '∞' : '$' + formatUsd(result.availableUsd) }}
        </p>
      </div>
    </div>

    <!-- Divider -->
    <div class="border-t border-slate-200 dark:border-slate-700 pt-4 space-y-3">
      <!-- Expiry -->
      <div class="flex items-center justify-between text-sm">
        <span class="text-slate-500">{{ t('result.expiry') }}</span>
        <span class="text-slate-700 dark:text-slate-300">{{ formattedExpiry }}</span>
      </div>

      <!-- Model Limits -->
      <div class="text-sm">
        <span class="text-slate-500">{{ t('result.modelLimits') }}：</span>
        <template v-if="!result.modelLimitsEnabled">
          <span class="text-slate-700 dark:text-slate-300">{{ t('result.allModels') }}</span>
        </template>
        <template v-else>
          <div class="flex flex-wrap gap-1.5 mt-1.5">
            <span
              v-for="(_, model) in result.modelLimits"
              :key="model"
              class="px-2 py-0.5 bg-slate-200 dark:bg-slate-700 rounded text-xs text-slate-700 dark:text-slate-300"
            >{{ model }}</span>
          </div>
        </template>
      </div>
    </div>

    <!-- Raw JSON Viewer -->
    <div class="border-t border-slate-200 dark:border-slate-700 pt-4 mt-4">
      <button
        class="text-sm text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200 transition-colors"
        @click="showRawJson = !showRawJson"
      >{{ showRawJson ? t('result.hideJson') : t('result.showJson') }}</button>
      <Transition
        enter-active-class="transition-all duration-300 ease-out"
        enter-from-class="opacity-0 max-h-0"
        enter-to-class="opacity-100 max-h-[20rem]"
        leave-active-class="transition-all duration-200 ease-in"
        leave-from-class="opacity-100 max-h-[20rem]"
        leave-to-class="opacity-0 max-h-0"
      >
        <pre
          v-if="showRawJson"
          class="mt-3 bg-slate-100 dark:bg-slate-900 rounded-lg p-4 overflow-x-auto max-h-80 overflow-y-auto text-xs text-slate-700 dark:text-slate-300"
          style="font-family: 'JetBrains Mono', monospace"
        >{{ JSON.stringify(result.rawJson, null, 2) }}</pre>
      </Transition>
    </div>
  </div>
</template>
