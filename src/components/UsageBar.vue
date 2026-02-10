<script setup>
import { computed } from 'vue'

const props = defineProps({
  percent: { type: Number, default: 0 }
})

const barColor = computed(() => {
  if (props.percent >= 80) return 'bg-red-500'
  if (props.percent >= 50) return 'bg-yellow-500'
  return 'bg-emerald-500'
})

const clampedPercent = computed(() => Math.min(100, Math.max(0, props.percent)))
</script>

<template>
  <div>
    <div class="h-2.5 bg-slate-200 dark:bg-slate-700 rounded-full overflow-hidden">
      <div
        :class="barColor"
        class="h-full rounded-full transition-all duration-700 ease-out"
        :style="{ width: clampedPercent + '%' }"
      />
    </div>
    <p class="text-xs text-slate-500 dark:text-slate-400 text-right mt-1">{{ clampedPercent.toFixed(1) }}%</p>
  </div>
</template>
