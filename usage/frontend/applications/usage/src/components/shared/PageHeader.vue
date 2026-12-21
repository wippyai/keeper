<script setup lang="ts">
import { Icon } from '@iconify/vue'

defineProps<{
  title: string
  count?: number | string
  loading?: boolean
}>()

const emit = defineEmits<{ refresh: [] }>()
</script>

<template>
  <div class="shrink-0 px-4 py-2 flex items-center justify-between gap-3" style="border-bottom: 1px solid var(--p-content-border-color)">
    <div class="flex items-center gap-2">
      <span class="text-xs font-medium" style="color: var(--p-text-color)">{{ title }}</span>
      <span v-if="count !== undefined" class="text-[10px]" style="color: var(--p-text-muted-color)">{{ count }}</span>
      <Icon v-if="loading" icon="tabler:loader-2" class="w-3.5 h-3.5 animate-spin text-accent-500" />
    </div>
    <div class="flex items-center gap-2">
      <slot />
      <button type="button" class="p-1 rounded" style="color: var(--p-text-muted-color)" aria-label="Refresh usage" :disabled="loading" @click="emit('refresh')">
        <Icon icon="tabler:refresh" class="w-3.5 h-3.5" :class="{ 'animate-spin': loading }" />
      </button>
    </div>
  </div>
</template>
