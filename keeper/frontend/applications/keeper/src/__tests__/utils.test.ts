import { describe, expect, it } from 'vitest'
import { entryClasses } from '../utils'

describe('classes of an entry', () => {
  it('reads one word and a list alike', () => {
    expect(entryClasses({ class: 'public' })).toEqual(['public'])
    expect(entryClasses({ class: ['public', 'chat'] })).toEqual(['public', 'chat'])
    expect(entryClasses({ class: 7 })).toEqual([])
    expect(entryClasses(undefined)).toEqual([])
  })
})
