<script setup>
import { ref } from 'vue'
import { parseInput } from '../composables/useClipboard.js'
import { t } from '../composables/useI18n.js'

const pasteText = ref('')
const detectedInfo = ref(null)
const filled = ref(false)

const emit = defineEmits(['detected'])

function handleInput() {
  filled.value = false
  if (!pasteText.value.trim()) {
    detectedInfo.value = null
    return
  }
  const parsed = parseInput(pasteText.value)
  if (parsed.url || parsed.token) {
    detectedInfo.value = parsed
  }
}

function fillForm() {
  const parsed = parseInput(pasteText.value)
  if (parsed.url || parsed.token) {
    detectedInfo.value = parsed
    emit('detected', { ...parsed })
    filled.value = true
    setTimeout(() => { filled.value = false }, 1500)
  }
}

function handleDrop(e) {
  e.preventDefault()
  const text = e.dataTransfer.getData('text/plain')
  if (text) {
    pasteText.value = text
    handleInput()
  }
}
</script>

<template>
  <div
    class="bg-slate-200/50 dark:bg-slate-800/50 rounded-xl p-4 border border-dashed border-slate-300 dark:border-slate-600 transition-colors focus-within:border-indigo-500/50"
    @dragover.prevent
    @drop="handleDrop"
  >
    <textarea
      v-model="pasteText"
      rows="4"
      class="w-full bg-transparent text-slate-800 dark:text-slate-200 placeholder-slate-400 dark:placeholder-slate-500 resize-none outline-none font-mono text-sm leading-relaxed"
      :placeholder="t('paste.placeholder')"
      @input="handleInput"
    />
    <div v-if="detectedInfo" class="mt-2 flex items-center justify-between">
      <div class="text-sm text-emerald-500 dark:text-emerald-400 flex items-center gap-1">
        <span v-if="detectedInfo.url">✓ {{ t('paste.urlDetected') }}</span>
        <span v-if="detectedInfo.url && detectedInfo.token" class="text-slate-400 dark:text-slate-500 mx-1">|</span>
        <span v-if="detectedInfo.token">✓ {{ t('paste.tokenDetected') }}</span>
      </div>
      <button
        type="button"
        :class="filled
          ? 'px-3 py-1 text-sm font-medium text-white bg-emerald-600 rounded-lg transition-colors'
          : 'px-3 py-1 text-sm font-medium text-white bg-indigo-600 hover:bg-indigo-500 rounded-lg transition-colors'"
        @click="fillForm"
      >
        {{ filled ? '✓ ' + t('paste.fillForm') : t('paste.fillForm') }}
      </button>
    </div>
  </div>
</template>
