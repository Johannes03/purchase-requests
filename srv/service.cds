using { purchaserequests as db } from '../db/schema';

// OData V4 service, served at /odata/v4/purchase-request
service PurchaseRequestService {

  // Main entity
  entity PurchaseRequests as projection on db.PurchaseRequests;

  // Status texts, read-only
  @readonly
  entity StatusCodes as projection on db.StatusCodes;
}