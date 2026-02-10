import { ref } from 'vue'

export function useTokenQuery() {
  const loading = ref(false)
  const error = ref(null)
  const result = ref(null)

  async function query(baseUrl, token, rate = 500000) {
    loading.value = true
    error.value = null
    result.value = null

    try {
      const url = baseUrl.replace(/\/+$/, '') + '/api/usage/token/'
      const response = await fetch(url, {
        method: 'GET',
        headers: { 'Authorization': `Bearer ${token}` }
      })

      if (!response.ok) {
        if (response.status === 401) throw new Error('认证失败 (401)，请检查 Token')
        if (response.status === 404) throw new Error('API 端点未找到 (404)，请检查 URL')
        throw new Error(`请求失败 (HTTP ${response.status})`)
      }

      const json = await response.json()
      const data = json.data || {}

      const totalGranted = data.total_granted || 0
      const totalUsed = data.total_used || 0
      const totalAvailable = data.total_available || 0
      const unlimitedQuota = data.unlimited_quota || false
      const usagePercent = (!unlimitedQuota && totalGranted > 0)
        ? parseFloat(((totalUsed / totalGranted) * 100).toFixed(2))
        : 0

      result.value = {
        tokenName: data.name || 'Unknown',
        totalGranted,
        totalUsed,
        totalAvailable,
        grantedUsd: unlimitedQuota ? null : (totalGranted / rate).toFixed(2),
        usedUsd: (totalUsed / rate).toFixed(2),
        availableUsd: unlimitedQuota ? null : (totalAvailable / rate).toFixed(2),
        usagePercent,
        expiresAt: data.expires_at || 0,
        unlimitedQuota,
        modelLimitsEnabled: data.model_limits_enabled || false,
        modelLimits: data.model_limits || {},
        rawJson: json
      }
    } catch (e) {
      const msg = e.message || ''
      if (msg === 'Failed to fetch' || msg.includes('NetworkError') || msg.includes('network')) {
        error.value = '网络请求失败，请检查：\n1. 转发地址是否正确\n2. 目标服务器是否允许跨域 (CORS)\n3. 网络连接是否正常'
      } else if (msg.includes('timeout') || msg.includes('Timeout')) {
        error.value = '请求超时，服务器未响应，请稍后重试'
      } else if (msg.includes('JSON') || msg.includes('Unexpected token')) {
        error.value = '响应格式异常，服务器返回的不是有效的 JSON 数据'
      } else {
        error.value = msg || '查询失败，请检查输入后重试'
      }
    } finally {
      loading.value = false
    }
  }

  return { loading, error, result, query }
}
