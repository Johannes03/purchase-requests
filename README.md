# Purchase Requests

Bestellanforderungen anlegen, bearbeiten, genehmigen und ablehnen.
SAP CAP (Node.js, TypeScript), OData V4, SQLite, Fiori Elements (List Report + Object Page).

## Voraussetzungen

- Node.js 22 oder neuer
- SAP CDS Development Kit: `npm install -g @sap/cds-dk`

## Starten

```bash
npm install
cds watch
```

- App: <http://localhost:4004/purchaserequests/index.html>
- OData-Service: <http://localhost:4004/odata/v4/purchase-request>

Tests (startet den Server mit In-Memory-Datenbank):

```bash
npm test
```

## Technische Entscheidungen

- **SQLite In-Memory + CSV-Beispieldaten** (`db/data/`): Jeder Start liefert denselben Ausgangszustand. Änderungen gehen beim Neustart verloren (bewusst, für reproduzierbare Demos und Tests).
- **Status als Codeliste** (`StatusCodes`): übersetzbare Texte und Farbe (Criticality) kommen aus den Daten, nicht aus der UI.
- **Draft** (`@odata.draft.enabled`): Fiori-Standard für Bearbeiten, Speichern und Verwerfen.
- **Geschäftsregeln im Backend** (`srv/service.ts`), damit sie auch bei direkten OData-Aufrufen gelten:
  - Gesamtbetrag = Menge × Stückpreis, immer serverseitig berechnet (`totalAmount` ist `@readonly`).
  - Menge (ganze Zahl) und Stückpreis müssen > 0 sein.
  - Nur OPEN-Anforderungen dürfen geändert, gelöscht, genehmigt oder abgelehnt werden (sonst 409).
  - Genehmigen/Ablehnen ist gesperrt, solange die Anforderung bearbeitet wird (offener Draft).
  - Statuswechsel als ein `UPDATE ... WHERE status = 'OPEN'`: zwei gleichzeitige Genehmigungen können sich nicht überschreiben.
- **Fehlermeldungen** über Message-Keys (`_i18n/messages*.properties`, Englisch und Deutsch), mit `target` am betroffenen Feld.
- **UI nur über Annotationen** (`app/purchaserequests/annotations.cds`), kein eigener UI5-Code:
  - `@Core.OperationAvailable`: Genehmigen/Ablehnen nur bei OPEN und nicht im Bearbeitungsmodus.
  - `UI.UpdateHidden` / `UI.DeleteHidden`: Bearbeiten/Löschen bei finalem Status ausgeblendet.
  - Side Effects: Status wird nach Genehmigen/Ablehnen ohne Neuladen aktualisiert.

## Fiori Design Guidelines

- Genehmigen/Ablehnen als abschließende Aktionen im Footer der Object Page, in der Liste in der Tabellen-Toolbar.
- Status mit semantischen Farben: offen (orange), genehmigt (grün), abgelehnt (rot).
- Die Beschreibung ist nicht in der Liste, sondern nur auf der Object Page, damit die Tabelle kompakt bleibt.

## Bekannte Einschränkungen

- Keine Authentifizierung: „Angefordert von“ ist ein Freitextfeld, jeder darf genehmigen.
- Keine Persistenz über Neustarts (siehe oben).
- Feldlabels nur auf Englisch; Fehlermeldungen und Statustexte auch auf Deutsch.
- Tests prüfen die OData-API, nicht die UI.

## Zeitaufwand (geschätzt)

| Phase | Zeit |
|---|---|
| Aufgabe analysieren, Recherche |  |
| Setup, Datenmodell, Beispieldaten |  |
| Service und Geschäftslogik |  |
| Fiori-App und Annotationen | |
| Tests |  |
| README |  |
| **Gesamt** | **~** |
