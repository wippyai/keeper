// Lightweight syntax highlighter: comments, strings, numbers, keywords and
// types per common language. The output is HTML-escaped text inside
// <span class="hl-*"> wrappers, coloured by MarkdownContent.
function escapeHtml(s: string): string {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
}

interface Token { type: string; value: string }

const LANG_RULES: Record<string, Array<{ type: string; re: RegExp }>> = {
  lua: [
    { type: 'comment', re: /--\[\[[\s\S]*?\]\]|--[^\n]*/y },
    { type: 'string', re: /\[\[[\s\S]*?\]\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'/y },
    { type: 'number', re: /\b0x[0-9a-fA-F]+\b|\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b/y },
    { type: 'keyword', re: /\b(?:and|break|do|else|elseif|end|false|for|function|goto|if|in|local|nil|not|or|repeat|return|then|true|until|while)\b/y },
    { type: 'builtin', re: /\b(?:require|print|pairs|ipairs|tostring|tonumber|type|setmetatable|getmetatable|rawget|rawset|select|error|pcall|xpcall|assert|next|string|table|math|io|os|coroutine)\b/y },
    { type: 'function', re: /\b[A-Za-z_]\w*(?=\s*\()/y },
    { type: 'punct', re: /[{}()\[\];,]/y },
    { type: 'op', re: /[=+\-*/%<>!~&|^]+/y },
    { type: 'ident', re: /\b[A-Za-z_]\w*\b/y },
  ],
  yaml: [
    { type: 'comment', re: /#[^\n]*/y },
    { type: 'string', re: /"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'/y },
    { type: 'key', re: /(?<=^|\n)\s*[A-Za-z_][\w.-]*(?=\s*:)/y },
    { type: 'punct', re: /[:|>{}\[\],-]/y },
    { type: 'number', re: /\b\d+(?:\.\d+)?\b/y },
    { type: 'literal', re: /\b(?:true|false|null|yes|no|on|off)\b/y },
    { type: 'value', re: /[^\s#:|>{}\[\],-]+/y },
  ],
  json: [
    { type: 'string', re: /"(?:\\.|[^"\\])*"/y },
    { type: 'number', re: /-?\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b/y },
    { type: 'literal', re: /\b(?:true|false|null)\b/y },
    { type: 'punct', re: /[{}\[\],:]/y },
  ],
  bash: [
    { type: 'comment', re: /#[^\n]*/y },
    { type: 'string', re: /"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'/y },
    { type: 'keyword', re: /\b(?:if|then|else|elif|fi|case|esac|for|while|until|do|done|in|function|select|return|break|continue|exit)\b/y },
    { type: 'builtin', re: /\b(?:echo|cd|ls|rm|mv|cp|cat|grep|sed|awk|find|export|set|unset|source|read|test|true|false|exec|eval|trap|local)\b/y },
    { type: 'flag', re: /(?<=\s)-{1,2}[A-Za-z][A-Za-z0-9-]*\b/y },
    { type: 'var', re: /\$\{?[A-Za-z_][\w]*\}?/y },
    { type: 'number', re: /\b\d+\b/y },
    { type: 'punct', re: /[|&;()<>{}]/y },
  ],
  typescript: [
    { type: 'comment', re: /\/\*[\s\S]*?\*\/|\/\/[^\n]*/y },
    { type: 'string', re: /`(?:\\.|[^`\\])*`|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'/y },
    { type: 'keyword', re: /\b(?:async|await|break|case|catch|class|const|continue|debugger|default|delete|do|else|enum|export|extends|finally|for|from|function|if|import|in|instanceof|interface|let|new|null|of|return|super|switch|this|throw|true|false|try|type|typeof|undefined|var|void|while|with|yield)\b/y },
    { type: 'type', re: /\b(?:string|number|boolean|any|unknown|never|object|Record|Promise|Array|Map|Set|Date|RegExp|Error)\b/y },
    { type: 'function', re: /\b[A-Za-z_$][\w$]*(?=\s*\()/y },
    { type: 'number', re: /\b0x[0-9a-fA-F]+\b|\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b/y },
    { type: 'punct', re: /[{}()\[\];,.:]/y },
    { type: 'op', re: /[=+\-*/%<>!?~&|^]+/y },
    { type: 'ident', re: /\b[A-Za-z_$][\w$]*\b/y },
  ],
}
LANG_RULES.ts = LANG_RULES.typescript
LANG_RULES.js = LANG_RULES.typescript
LANG_RULES.javascript = LANG_RULES.typescript
LANG_RULES.sh = LANG_RULES.bash
LANG_RULES.shell = LANG_RULES.bash
LANG_RULES.zsh = LANG_RULES.bash
LANG_RULES.yml = LANG_RULES.yaml

function tokenize(code: string, lang: string): Token[] {
  const rules = LANG_RULES[lang]
  if (!rules) return [{ type: 'plain', value: code }]
  const tokens: Token[] = []
  let i = 0
  while (i < code.length) {
    const ch = code[i]
    if (ch === ' ' || ch === '\t' || ch === '\n' || ch === '\r') {
      let j = i
      while (j < code.length && /[\s]/.test(code[j])) j++
      tokens.push({ type: 'ws', value: code.slice(i, j) })
      i = j
      continue
    }
    let matched = false
    for (const rule of rules) {
      rule.re.lastIndex = i
      const m = rule.re.exec(code)
      if (m && m.index === i && m[0].length > 0) {
        tokens.push({ type: rule.type, value: m[0] })
        i += m[0].length
        matched = true
        break
      }
    }
    if (!matched) {
      tokens.push({ type: 'plain', value: code[i] })
      i++
    }
  }
  return tokens
}

export function highlightCode(code: string, lang: string): string {
  if (!lang || !LANG_RULES[lang]) return escapeHtml(code)
  const tokens = tokenize(code, lang)
  let out = ''
  for (const t of tokens) {
    const v = escapeHtml(t.value)
    if (t.type === 'ws' || t.type === 'plain') { out += v; continue }
    out += `<span class="hl-${t.type}">${v}</span>`
  }
  return out
}
