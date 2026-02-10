import { ref } from 'vue'
import { getItem, setItem } from './useStorage.js'

const STORAGE_KEY = 'token-checker-history'
const MAX_RECORDS = 100

function maskToken(token) {
  if (!token || token.length < 10) return '***'
  return token.slice(0, 6) + '...' + token.slice(-4)
}

const records = ref(getItem(STORAGE_KEY, []))

function save() {
  setItem(STORAGE_KEY, records.value)
}

export function useHistory() {

  function addRecord(data) {
    const record = {
      id: Date.now(),
      timestamp: new Date().toISOString(),
      url: data.url,
      tokenName: data.tokenName || 'Unknown',
      usagePercent: data.usagePercent || 0,
      grantedUsd: data.grantedUsd || '0.00',
      usedUsd: data.usedUsd || '0.00',
      availableUsd: data.availableUsd || '0.00',
      token: maskToken(data.token),
      rawToken: data.token,
      rate: data.rate || 500000
    }
    records.value.unshift(record)
    if (records.value.length > MAX_RECORDS) {
      records.value = records.value.slice(0, MAX_RECORDS)
    }
    save()
  }

  function removeRecord(id) {
    records.value = records.value.filter(r => r.id !== id)
    save()
  }

  function clearAll() {
    records.value = []
    save()
  }

  function exportData() {
    return JSON.stringify(records.value, null, 2)
  }

  function importData(json) {
    const data = JSON.parse(json)
    if (!Array.isArray(data)) throw new Error('数据格式错误：应为数组')
    records.value = data
    save()
  }

  return { records, addRecord, removeRecord, clearAll, exportData, importData }
}
