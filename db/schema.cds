namespace purchaserequests;

using {
  cuid,
  managed,
  sap.common.CodeList
} from '@sap/cds/common';

/**
 * Bestellanforderung.
 * ID (cuid), createdAt/createdBy (managed) kommen aus @sap/cds/common.
 */
entity PurchaseRequests : cuid, managed {
  title       : String(100);
  description : String(1000);
  requestedBy : String(100);
  quantity    : Integer;
  unitPrice   : Decimal(15, 2);
  totalAmount : Decimal(15, 2);
  currency    : String(3) default 'EUR';
  status      : Association to StatusCodes default 'OPEN';
}

/**
 * Statuswerte als Codeliste: übersetzbare Texte + Criticality für die UI.
 * OPEN = 2 (Warnung, Handlungsbedarf), APPROVED = 3 (positiv), REJECTED = 1 (negativ)
 */
entity StatusCodes : CodeList {
  key code        : String(10);
      criticality : Integer;
}
