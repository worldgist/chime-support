import { strict as assert } from 'node:assert'
import { test } from 'node:test'
import { formatSmtpSender, parseSmtpSender } from './smtpSender.js'

test('preserves existing senders with or without display names', () => {
  assert.deepEqual(parseSmtpSender('Chime <support@example.com>'), {
    name: 'Chime',
    email: 'support@example.com',
  })
  assert.deepEqual(parseSmtpSender('support@example.com'), {
    name: '',
    email: 'support@example.com',
  })
})

test('round-trips sender names containing commas, quotes, and backslashes', () => {
  const sender = { name: 'Doe, "Jane" \\ Team', email: 'support@example.com' }
  assert.deepEqual(parseSmtpSender(formatSmtpSender(sender.name, sender.email)), sender)
  assert.equal(formatSmtpSender('', sender.email), sender.email)
})
