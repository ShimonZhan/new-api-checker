export function parseInput(text) {
  if (!text || !text.trim()) return { url: null, token: null, rate: null }

  let url = null, token = null, rate = null

  // 策略1: JSON 解析
  try {
    const trimmed = text.trim()
    if (trimmed.startsWith('{')) {
      const json = JSON.parse(trimmed)
      // 支持 { env: { ANTHROPIC_BASE_URL, ANTHROPIC_AUTH_TOKEN } } 格式
      const env = json.env || json
      for (const [key, value] of Object.entries(env)) {
        const k = key.toUpperCase()
        if (!token && (k.includes('TOKEN') || k.includes('KEY') || k.includes('AUTH')) && typeof value === 'string' && value.startsWith('sk-')) {
          token = value
        }
        if (!url && (k.includes('URL') || k.includes('BASE') || k.includes('HOST') || k.includes('ENDPOINT')) && typeof value === 'string' && value.startsWith('http')) {
          url = value
        }
      }
      if (url || token) return { url, token, rate }
    }
  } catch {}

  // 策略2: 环境变量 KEY=VALUE 格式
  const envLines = text.match(/(?:export\s+)?(\w+)\s*=\s*["']?([^\s"']+)["']?/g)
  if (envLines) {
    for (const line of envLines) {
      const match = line.match(/(?:export\s+)?(\w+)\s*=\s*["']?([^\s"']+)["']?/)
      if (match) {
        const [, key, value] = match
        const k = key.toUpperCase()
        if (!token && (k.includes('TOKEN') || k.includes('KEY') || k.includes('AUTH')) && value.startsWith('sk-')) {
          token = value
        }
        if (!url && (k.includes('URL') || k.includes('BASE') || k.includes('HOST')) && value.startsWith('http')) {
          url = value
        }
      }
    }
    if (url || token) return { url, token, rate }
  }

  // 策略3: 裸值提取
  const tokenMatch = text.match(/\bsk-[a-zA-Z0-9]{10,}\b/)
  if (tokenMatch) token = tokenMatch[0]

  const urlMatch = text.match(/https?:\/\/[^\s"'<>]+/)
  if (urlMatch) url = urlMatch[0].replace(/[,;)}\]]+$/, '')

  return { url, token, rate }
}
