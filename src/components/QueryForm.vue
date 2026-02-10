<script setup>
import { t } from '../composables/useI18n.js'

const props = defineProps({
  modelValue: { type: Object, default: () => ({ url: '', token: '', rate: 500000 }) },
  loading: { type: Boolean, default: false }
})

const emit = defineEmits(['submit'])

function handleSubmit() {
  if (!props.modelValue.url || !props.modelValue.token) return
  emit('submit', { ...props.modelValue })
}
</script>

<template>
  <form class="space-y-4" @submit.prevent="handleSubmit">
    <!-- API URL -->
    <div class="flex flex-col">
      <label class="text-sm font-medium text-slate-700 dark:text-slate-300 mb-1">{{ t('form.urlLabel') }}</label>
      <input
        v-model="modelValue.url"
        type="url"
        :placeholder="t('form.urlPlaceholder')"
        class="w-full px-4 py-3 bg-slate-100 dark:bg-slate-900 border border-slate-300 dark:border-slate-600 rounded-lg
               text-slate-900 dark:text-slate-100 placeholder-slate-400 dark:placeholder-slate-500
               focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500/50
               outline-none transition-colors"
      />
    </div>

    <!-- Token -->
    <div class="flex flex-col">
      <label class="text-sm font-medium text-slate-700 dark:text-slate-300 mb-1">{{ t('form.tokenLabel') }}</label>
      <input
        v-model="modelValue.token"
        type="text"
        :placeholder="t('form.tokenPlaceholder')"
        class="w-full px-4 py-3 bg-slate-100 dark:bg-slate-900 border border-slate-300 dark:border-slate-600 rounded-lg
               text-slate-900 dark:text-slate-100 placeholder-slate-400 dark:placeholder-slate-500 font-mono
               focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500/50
               outline-none transition-colors"
      />
    </div>

    <!-- Rate -->
    <div class="flex flex-col">
      <label class="text-sm font-medium text-slate-700 dark:text-slate-300 mb-1">{{ t('form.rateLabel') }}</label>
      <input
        v-model.number="modelValue.rate"
        type="number"
        min="1"
        :placeholder="t('form.ratePlaceholder')"
        class="w-full px-4 py-3 bg-slate-100 dark:bg-slate-900 border border-slate-300 dark:border-slate-600 rounded-lg
               text-slate-900 dark:text-slate-100 placeholder-slate-400 dark:placeholder-slate-500
               focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500/50
               outline-none transition-colors"
      />
    </div>

    <!-- Submit -->
    <button
      type="submit"
      :disabled="!modelValue.url || !modelValue.token || loading"
      class="w-full py-3 px-6 bg-indigo-600 hover:bg-indigo-500 disabled:bg-slate-300 dark:disabled:bg-slate-700 disabled:cursor-not-allowed
             text-white font-medium rounded-xl transition-colors flex items-center justify-center gap-2"
    >
      <svg
        v-if="loading"
        class="w-5 h-5 animate-spin"
        fill="none"
        viewBox="0 0 24 24"
      >
        <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4" />
        <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z" />
      </svg>
      <span>{{ loading ? t('form.querying') : t('form.query') }}</span>
    </button>
  </form>
</template>
