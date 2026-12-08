using {purchaserequests as db} from '../db/schema';

// OData V4 service, served at /odata/v4/purchase-request
service PurchaseRequestService {

    // Draft: Fiori standard for edit, save and discard
    @odata.draft.enabled
    entity PurchaseRequests as projection on db.PurchaseRequests
        actions { // bound to one request, logic in service.ts
            action approveRequest() returns PurchaseRequests;
            action rejectRequest()  returns PurchaseRequests;
        };

    // Status texts, read-only
    @readonly
    entity StatusCodes      as projection on db.StatusCodes;
}

// Input rules: client values for read-only fields are ignored
annotate PurchaseRequestService.PurchaseRequests with {
    title       @mandatory;
    requestedBy @mandatory;
    quantity    @mandatory;
    unitPrice   @mandatory;
    totalAmount @readonly;
    currency    @readonly;
    status      @readonly;
};
