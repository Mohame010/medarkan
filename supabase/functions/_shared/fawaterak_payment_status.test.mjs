import assert from 'node:assert/strict';
import test from 'node:test';

import { isFawaterakInvoicePaid } from './fawaterak_payment_status.ts';

test('recognizes the official getInvoiceData paid flag', () => {
  assert.equal(isFawaterakInvoicePaid({ paid: 1 }), true);
  assert.equal(isFawaterakInvoicePaid({ paid: '1' }), true);
  assert.equal(isFawaterakInvoicePaid({ paid: true }), true);
});

test('keeps compatibility with invoice status variants', () => {
  assert.equal(isFawaterakInvoicePaid({ invoice_status: 'paid' }), true);
  assert.equal(isFawaterakInvoicePaid({ invoiceStatus: 'SUCCESS' }), true);
});

test('does not confirm an unpaid or invalid response', () => {
  assert.equal(isFawaterakInvoicePaid({ paid: 0 }), false);
  assert.equal(isFawaterakInvoicePaid({ paid: false }), false);
  assert.equal(isFawaterakInvoicePaid(null), false);
});
