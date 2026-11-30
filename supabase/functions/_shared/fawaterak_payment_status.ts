type FawaterakInvoiceData = Record<string, unknown>;

export function isFawaterakInvoicePaid(value: unknown): boolean {
  if (!value || typeof value !== 'object') return false;

  const data = value as FawaterakInvoiceData;
  const paid = data.paid;
  if (paid === true || paid === 1 || paid === '1') return true;

  const invoiceStatus = String(
    data.invoice_status ?? data.invoiceStatus ?? '',
  ).toLowerCase();
  return invoiceStatus === 'paid' ||
    invoiceStatus === 'success' ||
    invoiceStatus === '1';
}
