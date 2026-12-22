import { useEffect, useState } from 'react'
import AdminLayout from '../components/AdminLayout'
import { useNotifications } from '../context/NotificationContext'
import { formatSmtpSender, parseSmtpSender } from '../utils/smtpSender'

export default function AdminSmtp() {
  const { settings, updateSmtpSettings, loading, error: loadError, usingSupabase } = useNotifications()
  const [form, setForm] = useState({
    enabled: false,
    host: '',
    port: 587,
    username: '',
    password: '',
    senderName: 'Chime',
    senderEmail: 'support@chaincola.com',
    secure: false,
  })
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const { smtpEnabled, smtpHost, smtpPort, smtpUsername, smtpFrom, smtpSecure, smtpPasswordSet } = settings

  useEffect(() => {
    const sender = parseSmtpSender(smtpFrom || 'Chime <support@chaincola.com>')
    setForm((current) => ({
      ...current,
      enabled: Boolean(smtpEnabled),
      host: smtpHost || '',
      port: smtpPort || 587,
      username: smtpUsername || '',
      senderName: sender.name,
      senderEmail: sender.email,
      secure: Boolean(smtpSecure),
    }))
  }, [smtpEnabled, smtpHost, smtpPort, smtpUsername, smtpFrom, smtpSecure])

  async function handleSave(event) {
    event.preventDefault()
    setError('')
    setNotice('')
    if (form.enabled && (!form.host.trim() || !form.username.trim() || (!form.password && !smtpPasswordSet))) {
      setError('Enter the SMTP host, username, and password.')
      return
    }
    setSaving(true)
    const result = await updateSmtpSettings({
      ...form,
      from: formatSmtpSender(form.senderName, form.senderEmail),
    })
    setSaving(false)
    if (!result.ok) {
      setError(result.error)
      return
    }
    setForm((current) => ({ ...current, password: '' }))
    setNotice('SMTP configuration saved.')
  }

  return (
    <AdminLayout title="SMTP Configuration" subtitle="Configure the server used for outgoing email.">
      <section className="dash-card smtp-config-card">
        <form onSubmit={handleSave}>
          <div className="card-head">
            <div>
              <h2>SMTP Configuration</h2>
              <p>Use a private SMTP server instead of the Resend API. Passwords are stored encrypted.</p>
            </div>
            <label className="smtp-enable">
              <input
                type="checkbox"
                checked={form.enabled}
                onChange={(event) => setForm((current) => ({ ...current, enabled: event.target.checked }))}
              />
              Enable SMTP
            </label>
          </div>
          <div className="smtp-fields">
            <label>
              SMTP host
              <input
                value={form.host}
                onChange={(event) => setForm((current) => ({ ...current, host: event.target.value }))}
                placeholder="smtp.example.com"
              />
            </label>
            <label>
              Port
              <input
                type="number"
                min="1"
                max="65535"
                value={form.port}
                onChange={(event) => setForm((current) => ({ ...current, port: event.target.value }))}
              />
            </label>
            <label>
              Username
              <input
                value={form.username}
                onChange={(event) => setForm((current) => ({ ...current, username: event.target.value }))}
                placeholder="SMTP account username"
              />
            </label>
            <label>
              Password
              <input
                type="password"
                value={form.password}
                onChange={(event) => setForm((current) => ({ ...current, password: event.target.value }))}
                placeholder={smtpPasswordSet ? 'Leave blank to keep saved password' : 'SMTP password'}
              />
            </label>
            <label>
              Sender name
              <input
                value={form.senderName}
                onChange={(event) => setForm((current) => ({ ...current, senderName: event.target.value }))}
                placeholder="Sender name"
              />
            </label>
            <label>
              Sender email address
              <input
                type="email"
                required={form.enabled}
                value={form.senderEmail}
                onChange={(event) => setForm((current) => ({ ...current, senderEmail: event.target.value }))}
                placeholder="support@example.com"
              />
            </label>
            <label className="smtp-secure">
              <input
                type="checkbox"
                checked={form.secure}
                onChange={(event) => setForm((current) => ({ ...current, secure: event.target.checked }))}
              />
              Use implicit TLS (port 465)
            </label>
          </div>
          {(error || loadError) && <p className="login-error" role="alert">{error || loadError}</p>}
          {notice && <p className="login-copy" role="status">{notice}</p>}
          {!usingSupabase && <p className="login-error">Connect Supabase to configure SMTP.</p>}
          <div className="smtp-actions">
            <button className="dash-primary" type="submit" disabled={saving || loading || Boolean(loadError) || !usingSupabase}>
              {saving ? 'Saving...' : 'Save SMTP'}
            </button>
            {smtpPasswordSet && <small>Password is encrypted in Supabase Vault.</small>}
          </div>
        </form>
      </section>
    </AdminLayout>
  )
}
