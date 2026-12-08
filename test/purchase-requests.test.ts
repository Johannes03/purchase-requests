import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import cds from '@sap/cds';

// Prevents the UI5 dev server (livereload) from keeping the test process alive
process.env.CDS_PLUGIN_UI5_ACTIVE = 'false';

// Starts the CAP server with an in-memory database and the CSV sample data
const { GET, POST, PATCH } = cds.test(import.meta.dirname + '/..');

const BASE = '/odata/v4/purchase-request/PurchaseRequests';
const OPEN_1   = 'a1b2c3d4-0001-4000-8000-000000000001';
const OPEN_2   = 'a1b2c3d4-0002-4000-8000-000000000002';
const APPROVED = 'a1b2c3d4-0003-4000-8000-000000000003';

const active = (id: string) => `${BASE}(ID=${id},IsActiveEntity=true)`;
const draft  = (id: string) => `${BASE}(ID=${id},IsActiveEntity=false)`;

// Returns the error of a failed request instead of throwing
const failed = (request: Promise<unknown>) => request.then(
  () => assert.fail('request should have failed'),
  (error) => error.response,
);

describe('Purchase requests', () => {

  it('approves an OPEN request', async () => {
    const { data } = await POST(`${active(OPEN_1)}/approveRequest`, {});
    assert.equal(data.status_code, 'APPROVED');
  });

  it('rejects approving a request that is already APPROVED (409)', async () => {
    const response = await failed(POST(`${active(APPROVED)}/approveRequest`, {}));
    assert.equal(response.status, 409);
    assert.equal(response.data.error.code, 'REQUEST_NOT_OPEN');
  });

  it('rejects changing a request that is already APPROVED (409)', async () => {
    const response = await failed(PATCH(active(APPROVED), { title: 'Changed' }));
    assert.equal(response.status, 409);
  });

  it('rejects quantity 0 on create (400)', async () => {
    const response = await failed(POST(BASE, {
      title: 'Test', requestedBy: 'Tester', quantity: 0, unitPrice: 10, IsActiveEntity: true,
    }));
    assert.equal(response.status, 400);
    assert.equal(response.data.error.code, 'QUANTITY_INVALID');
  });

  it('ignores a status sent by the client on create', async () => {
    const { data } = await POST(BASE, {
      title: 'Test', requestedBy: 'Tester', quantity: 1, unitPrice: 10,
      status_code: 'APPROVED', IsActiveEntity: true,
    });
    assert.equal(data.status_code, 'OPEN'); // @readonly: client value is discarded
  });

  it('calculates the total while editing a draft', async () => {
    const { data: created } = await POST(BASE, {});           // new draft
    await PATCH(draft(created.ID), { unitPrice: 10.5 });
    const { data } = await PATCH(draft(created.ID), { quantity: 3 });
    assert.equal(Number(data.totalAmount), 31.5);              // Decimal arrives as string
  });

  it('rejects approving a request while it is being edited (409)', async () => {
    await POST(`${active(OPEN_2)}/draftEdit`, { PreserveChanges: true });
    const response = await failed(POST(`${active(OPEN_2)}/approveRequest`, {}));
    assert.equal(response.status, 409);
    assert.equal(response.data.error.code, 'REQUEST_LOCKED');

    // Status stays OPEN
    const { data } = await GET(active(OPEN_2));
    assert.equal(data.status_code, 'OPEN');
  });
});
