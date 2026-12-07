namespace purchaserequests;

using {
  cuid,
  managed,
  sap.common.CodeList
} from '@sap/cds/common';

// ID from cuid, createdAt/createdBy/modifiedAt/modifiedBy from managed
entity PurchaseRequests : cuid, managed {
  title       : String(100) not null;
  description : String(1000);
  requestedBy : String(100) not null;
  quantity    : Integer not null;
  unitPrice   : Decimal(15, 2) not null;
  totalAmount : Decimal(15, 2);                            // set by the backend only
  currency    : String(3) default 'EUR' not null;
  status      : Association to StatusCodes default 'OPEN'; // DB column: status_code
}

// Code list: translatable texts and UI color per status
entity StatusCodes : CodeList {
  key code        : String(10) not null; // OPEN | APPROVED | REJECTED
      criticality : Integer;    // 1 red, 2 orange, 3 green
}
