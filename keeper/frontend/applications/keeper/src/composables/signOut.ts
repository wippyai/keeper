import type { useApi, useHost } from './useWippy'

function errorStatus(error: unknown): number | null {
  if (typeof error !== 'object' || error === null || !('response' in error)) return null
  const response = error.response
  if (typeof response !== 'object' || response === null || !('status' in response)) return null
  return typeof response.status === 'number' ? response.status : null
}

export async function signOut(api: ReturnType<typeof useApi>, host: ReturnType<typeof useHost>) {
  try {
    await api.post('/api/v1/user/logout')
  } catch (error: unknown) {
    if (errorStatus(error) !== 401) {
      host.toast({
        severity: 'warn',
        summary: 'Sign out',
        detail: 'The session could not be ended on the server. It stays valid until it expires.',
        life: 6000,
      })
    }
  }
  host.logout()
}
