export function parseSmtpSender(value) {
  const raw = String(value || '').trim()
  const match = raw.match(/^(?:"((?:\\.|[^"\\])*)"|([^<>]*?))\s*<([^<>]+)>$/)
  if (!match) return { name: '', email: raw }
  return {
    name: (match[1] !== undefined ? match[1].replace(/\\(.)/g, '$1') : match[2]).trim(),
    email: match[3].trim(),
  }
}

export function formatSmtpSender(name, email) {
  const displayName = String(name || '').trim()
  const address = String(email || '').trim()
  if (!displayName || !address) return address
  return `"${displayName.replace(/([\\"])/g, '\\$1')}" <${address}>`
}
