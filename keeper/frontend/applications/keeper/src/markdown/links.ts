const WEB_SCHEMES = ['http:', 'https:']

// The scheme of an absolute address, read by the same URL parser that the
// browser uses to follow it; null for anything else.
function scheme(value: string): string | null {
  try {
    return new URL(value).protocol
  } catch {
    return null
  }
}

export function isWebAddress(value: string): boolean {
  return WEB_SCHEMES.includes(scheme(value) ?? '')
}

export function isLinkAddress(value: string): boolean {
  return isWebAddress(value) || scheme(value) === 'mailto:'
}

export function openExternal(url?: string) {
  if (!url || !isLinkAddress(url)) return
  try { window.parent.open(url, '_blank', 'noopener') } catch { window.open(url, '_blank', 'noopener') }
}
