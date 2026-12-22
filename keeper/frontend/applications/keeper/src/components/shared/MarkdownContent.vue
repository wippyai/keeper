<script setup lang="ts">
import { computed } from 'vue'
import { renderMarkdown, type MarkdownKind } from '../../markdown/render'

const props = withDefaults(defineProps<{
  content: string
  maxHeight?: string
  kind?: MarkdownKind
}>(), { kind: 'message' })

const rendered = computed(() => renderMarkdown(props.content, props.kind))
</script>

<template>
  <div
    class="md"
    :class="`md-${kind}`"
    :style="{ maxHeight: maxHeight || 'none', overflowY: maxHeight ? 'auto' : 'visible' }"
    v-html="rendered"
  />
</template>

<style scoped>
.md { font-size: 12px; line-height: 1.55; color: var(--p-text-color); word-break: break-word; }
.md :deep(p) { margin: 0 0 0.7em; }
.md :deep(> :first-child) { margin-top: 0; }
.md :deep(> :last-child) { margin-bottom: 0; }
.md :deep(h1),
.md :deep(h2),
.md :deep(h3),
.md :deep(h4),
.md :deep(h5),
.md :deep(h6) { font-weight: 600; line-height: 1.3; margin: 1em 0 0.45em; }
.md :deep(h1) { font-size: 1.2em; }
.md :deep(h2) { font-size: 1.1em; }
.md :deep(h3) { font-size: 1.05em; }
.md :deep(h4),
.md :deep(h5),
.md :deep(h6) { font-size: 1em; color: var(--p-text-muted-color); }
.md :deep(strong) { font-weight: 600; }
.md :deep(em) { font-style: italic; }
.md :deep(a) { color: var(--p-info-500); text-decoration: underline; }
.md :deep(img) { display: inline-block; max-width: 100%; height: auto; border-radius: 4px; }
.md :deep(ul),
.md :deep(ol) { margin: 0.4em 0 0.8em; padding-left: 22px; }
.md :deep(ul) { list-style: disc; }
.md :deep(ol) { list-style: decimal; }
.md :deep(li) { margin: 0.2em 0; }
.md :deep(li > p) { margin: 0; }
.md :deep(code) { background: var(--p-surface-100); padding: 1px 5px; border-radius: 3px; font-family: 'JetBrains Mono', monospace; font-size: 0.92em; }
.md :deep(pre) { background: var(--p-surface-100); border: 1px solid var(--p-content-border-color); border-radius: 6px; padding: 10px 14px; margin: 0.8em 0; overflow-x: auto; line-height: 1.55; }
.md :deep(pre code) { background: none; padding: 0; white-space: pre-wrap; }
.md :deep(hr) { border: 0; border-top: 1px solid var(--p-content-border-color); margin: 1.4em 0; }
.md :deep(blockquote) { border-left: 3px solid var(--p-info-500); padding: 4px 12px; margin: 0.8em 0; background: color-mix(in srgb, var(--p-info-500) 6%, transparent); }
.md :deep(table) { width: 100%; border-collapse: collapse; margin: 0.8em 0; font-size: 0.92em; }
.md :deep(th),
.md :deep(td) { padding: 6px 10px; border: 1px solid var(--p-content-border-color); vertical-align: top; }
.md :deep(th:not([align])) { text-align: left; }
.md :deep(th) { background: var(--p-surface-100); font-weight: 600; }
.md :deep(summary) { cursor: pointer; font-weight: 600; }

.md-document { font-size: 13px; line-height: 1.65; }
.md-document :deep(h1) { font-size: 1.6em; border-bottom: 1px solid var(--p-content-border-color); padding-bottom: 6px; }
.md-document :deep(h2) { font-size: 1.3em; border-bottom: 1px solid var(--p-content-border-color); padding-bottom: 5px; }
.md-document :deep(h3) { font-size: 1.1em; }

.md :deep(.hl-comment) { color: var(--p-text-muted-color); font-style: italic; }
.md :deep(.hl-string) { color: color-mix(in srgb, var(--p-success-500) 75%, var(--p-text-color) 25%); }
.md :deep(.hl-number),
.md :deep(.hl-flag) { color: color-mix(in srgb, var(--p-warn-500) 70%, var(--p-text-color) 30%); }
.md :deep(.hl-keyword),
.md :deep(.hl-literal) { color: var(--p-primary-color); font-weight: 600; }
.md :deep(.hl-builtin),
.md :deep(.hl-type),
.md :deep(.hl-var) { color: color-mix(in srgb, var(--p-info-500) 70%, var(--p-text-color) 30%); }
.md :deep(.hl-function) { color: color-mix(in srgb, var(--p-accent-500, var(--p-primary-color)) 75%, var(--p-text-color) 25%); }
.md :deep(.hl-key) { color: color-mix(in srgb, var(--p-info-500) 70%, var(--p-text-color) 30%); font-weight: 600; }
.md :deep(.hl-punct) { color: var(--p-text-muted-color); }
</style>
