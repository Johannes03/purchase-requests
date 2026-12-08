import cds from '@sap/cds';
import { PurchaseRequest, PurchaseRequests } from '#cds-models/PurchaseRequestService';

// Query builders (CQL)
const { SELECT, UPDATE } = cds.ql;

// Rounded to cents; Decimals arrive as strings in OData, hence Number()
const computeTotal = (quantity: number, unitPrice: number) =>
    Math.round(quantity * Number(unitPrice) * 100) / 100;

// Quantity: whole number > 0, unit price: > 0 (also false for undefined, null and NaN)
const isValidQuantity = (quantity: unknown) => Number.isInteger(quantity) && (quantity as number) > 0;
const isValidUnitPrice = (unitPrice: unknown) => Number(unitPrice) > 0;

// Linked to the service in service.cds by the same file name
export default class PurchaseRequestService extends cds.ApplicationService {
    // Registers all handlers once at server start
    override async init() {
        // Draft: live calculation of the total while the user is typing
        this.before('PATCH', PurchaseRequests.drafts, this.calculateTotal);

        // Only OPEN requests may be edited or deleted
        this.before(['EDIT', 'UPDATE', 'DELETE'], PurchaseRequests, this.assertOpen);

        // Validation + calculation on save (draft activation) and direct OData calls
        this.before(['CREATE', 'UPDATE'], PurchaseRequests, this.validateRequest);

        // Bound actions
        this.on(PurchaseRequest.actions.approveRequest, this.onApprove);
        this.on(PurchaseRequest.actions.rejectRequest, this.onReject);

        return super.init();
    }

    // Arrow functions keep `this` bound when passed as handlers
    private calculateTotal = async (req: cds.Request) => {
        // Only relevant if one of the two input fields changed
        if (!('quantity' in req.data) && !('unitPrice' in req.data)) return;

        const { quantity, unitPrice } = await this.withStoredValues(req);

        // Invalid input: clear the total, validateRequest reports the error on save
        req.data.totalAmount = (isValidQuantity(quantity) && isValidUnitPrice(unitPrice))
            ? computeTotal(quantity, unitPrice)
            : null;
    };

    // req.data only holds the changed fields, missing values are read from the database
    private withStoredValues = async (req: cds.Request) => {
        let { quantity, unitPrice } = req.data;
        // CREATE has no stored row yet; otherwise only read if a value is missing
        if (req.event !== 'CREATE' && (quantity === undefined || unitPrice === undefined)) {
            // req.subject: the addressed row (draft or active)
            const stored = await SELECT.one.from(req.subject).columns('quantity', 'unitPrice');
            // ??= assigns only if the left side is null or undefined
            quantity ??= stored?.quantity;
            unitPrice ??= stored?.unitPrice;
        }
        return { quantity, unitPrice };
    };

    private validateRequest = async (req: cds.Request) => {
        // UPDATE without quantity/unitPrice: stored values were already validated
        if (req.event === 'UPDATE' && !('quantity' in req.data) && !('unitPrice' in req.data)) return;

        const { quantity, unitPrice } = await this.withStoredValues(req);

        // req.error collects errors, so the UI shows all of them at once
        // Message keys are resolved from _i18n/messages.properties
        if (!isValidQuantity(quantity)) {
            req.error({ status: 400, message: 'QUANTITY_INVALID', target: 'quantity' });
        }
        if (!isValidUnitPrice(unitPrice)) {
            req.error({ status: 400, message: 'UNITPRICE_INVALID', target: 'unitPrice' });
        }

        if (req.errors) return;

        // Backend always recalculates, client values are never trusted
        req.data.totalAmount = computeTotal(quantity, unitPrice);
    };

    // Final statuses are immutable: 404 if missing, 409 if not OPEN
    private assertOpen = async (req: cds.Request) => {
        const request = await SELECT.one.from(req.subject).columns('status_code');

        // req.reject aborts the request immediately
        if (!request) {
            req.reject(404, 'REQUEST_NOT_FOUND');
        } else if (request.status_code !== 'OPEN') {
            req.reject({ status: 409, message: 'REQUEST_NOT_OPEN', args: [request.status_code] });
        }
    };

    // Both actions share the same logic, only the target status differs
    private onApprove = (req: cds.Request) => this.setFinalStatus(req, 'APPROVED');
    private onReject = (req: cds.Request) => this.setFinalStatus(req, 'REJECTED');

    private setFinalStatus = async (req: cds.Request, status: 'APPROVED' | 'REJECTED') => {
        // Someone is editing the request: a final status would make their draft unsaveable
        // req.params[0]: key of the addressed request
        const { ID } = req.params[0] as { ID: string };
        const draft = await SELECT.one.from(PurchaseRequests.drafts).columns('ID').where({ ID });
        if (draft) return req.reject(409, 'REQUEST_LOCKED');

        // Atomic: status check and update in one statement, no race between two approvers
        const updated = await UPDATE.entity(req.subject).with({ status_code: status }).where({ status_code: 'OPEN' });
        // updated = number of changed rows; 0 means not OPEN or not found
        if (!updated) {
            await this.assertOpen(req);              // rejects with the matching 404 or 409
            return req.reject(409, 'REQUEST_CHANGED'); // only reached in a race: status changed in between
        }

        return SELECT.one.from(req.subject); // action result: the updated request
    };
}