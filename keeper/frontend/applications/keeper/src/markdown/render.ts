import DOMPurify from 'dompurify'
import MarkdownIt from 'markdown-it'
import { highlightCode } from './highlight'
import { isLinkAddress, isWebAddress } from './links'

const ALLOWED_TAGS = [
  'a', 'abbr', 'b', 'blockquote', 'br', 'center', 'code', 'dd', 'del', 'details', 'div', 'dl', 'dt', 'em',
  'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'hr', 'i', 'img', 'ins', 'kbd', 'li', 'mark', 'ol', 'p', 'picture', 'pre',
  's', 'samp', 'small', 'source', 'span', 'strike', 'strong', 'sub', 'summary', 'sup', 'table', 'tbody', 'td', 'tfoot',
  'th', 'thead', 'tr', 'u', 'ul',
]
const ALLOWED_ATTR = [
  'align', 'alt', 'class', 'colspan', 'height', 'href', 'media', 'open', 'rowspan', 'src', 'srcset',
  'start', 'title', 'width',
]
const HIGHLIGHT_CLASS = /^hl-[a-z]+$/

const purifier = DOMPurify(window)

const ATTRIBUTE_CHECKS: Record<string, (value: string) => boolean> = {
  class: value => HIGHLIGHT_CLASS.test(value),
  href: isLinkAddress,
  src: isWebAddress,
  // One address with an optional size, as theme-dependent logos use it.
  srcset: value => /^[^\s,]+(\s+[\d.]+[wx])?$/.test(value.trim()) && isWebAddress(value.trim().split(/\s/)[0]),
}

purifier.addHook('uponSanitizeAttribute', (_node, attr) => {
  const check = ATTRIBUTE_CHECKS[attr.attrName]
  if (check && !check(attr.attrValue)) attr.keepAttr = false
})

purifier.addHook('afterSanitizeAttributes', (node) => {
  if (node.nodeName === 'A' && node.hasAttribute('href')) {
    node.setAttribute('target', '_blank')
    node.setAttribute('rel', 'noopener noreferrer')
  }
  if (node.nodeName === 'IMG') {
    node.setAttribute('loading', 'lazy')
    node.setAttribute('referrerpolicy', 'no-referrer')
  }
})

function parser(options: { html: boolean; breaks: boolean }) {
  const md = new MarkdownIt({ ...options, linkify: true, highlight: (code, lang) => highlightCode(code, lang.toLowerCase()) })
  // Only written-out addresses become links: file names such as README.md stay text.
  md.linkify.set({ fuzzyLink: false, fuzzyEmail: false })
  // Column alignment travels as an attribute: the sanitizer keeps no styles.
  md.core.ruler.push('cell_alignment', (state) => {
    for (const token of state.tokens) {
      const style = token.type === 'th_open' || token.type === 'td_open' ? token.attrGet('style') : null
      if (style) token.attrs = [['align', String(style).replace('text-align:', '')]]
    }
  })
  return md
}

// A message shows its HTML as text and its images as links, so reading a chat
// requests nothing from other hosts. A document keeps the allowed elements.
const parsers = {
  message: parser({ html: false, breaks: true }).disable('image'),
  document: parser({ html: true, breaks: false }),
}

export type MarkdownKind = keyof typeof parsers

export function renderMarkdown(text: string, kind: MarkdownKind): string {
  if (!text) return ''
  return purifier.sanitize(parsers[kind].render(text), {
    ALLOWED_TAGS,
    ALLOWED_ATTR,
    ALLOW_ARIA_ATTR: false,
    ALLOW_DATA_ATTR: false,
  })
}
