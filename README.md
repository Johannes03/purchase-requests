# Purchase Requests

Bestellanforderungen anlegen, bearbeiten, genehmigen und ablehnen.
SAP CAP (Node.js, TypeScript), OData V4, SQLite, Fiori Elements (List Report + Object Page).

## Voraussetzungen

- Node.js 22 oder neuer
- SAP CDS Development Kit: `npm install -g @sap/cds-dk`

## Starten

```bash
git clone https://github.com/Johannes03/purchase-requests.git
cd purchase-requests
npm install
cds watch
```

- App: <http://localhost:4004/purchaserequests/index.html> (Deutsch: `?sap-language=de`)
- OData-Service: <http://localhost:4004/odata/v4/purchase-request>

Tests (eigener Server mit In-Memory-Datenbank):

```bash
npm test
```

## Technische Entscheidungen

- **SQLite In-Memory + CSV-Beispieldaten** (`db/data/`): jeder Start liefert denselben Ausgangszustand, reproduzierbar für Demo und Tests.
- **Status als Codeliste** (`StatusCodes`): übersetzbare Texte und Farbe (Criticality) kommen aus den Daten, nicht aus der UI.
- **Draft** (`@odata.draft.enabled`): Fiori-Standard für Bearbeiten, Speichern und Verwerfen.
- **Actions `approveRequest` / `rejectRequest`**: `reject` würde die gleichnamige Methode von `cds.ApplicationService` überdecken.
- **Geschäftsregeln im Backend** (`srv/service.ts`), damit sie auch bei direkten OData-Aufrufen gelten:
  - Gesamtbetrag = Menge × Einzelpreis, immer serverseitig berechnet.
  - Menge (ganze Zahl) und Einzelpreis müssen > 0 sein.
  - Neue Anforderungen starten als OPEN; Status und Gesamtbetrag sind `@readonly`, Client-Werte werden ignoriert.
  - Nur OPEN-Anforderungen dürfen geändert, gelöscht, genehmigt oder abgelehnt werden (sonst 409).
  - Genehmigen/Ablehnen ist gesperrt, solange die Anforderung bearbeitet wird (offener Draft).
  - Statuswechsel als ein `UPDATE ... WHERE status_code = 'OPEN'`: gleichzeitige Aufrufe können sich nicht überschreiben.
- **Fehlermeldungen** über Message-Keys (`_i18n/messages*.properties`), mit `target` am betroffenen Feld.
- **Mehrsprachig** (Englisch/Deutsch) über `_i18n/`; die Sprache folgt dem Browser.
- **UI nur über Annotationen** (`app/purchaserequests/annotations.cds`), kein eigener UI5-Code:
  - `@Core.OperationAvailable`: Genehmigen/Ablehnen nur bei OPEN und nicht im Bearbeitungsmodus.
  - `UI.UpdateHidden` / `UI.DeleteHidden`: Bearbeiten/Löschen bei finalem Status ausgeblendet.
  - Side Effects: Gesamtbetrag wird beim Bearbeiten sofort neu berechnet, Status nach Genehmigen/Ablehnen ohne Neuladen aktualisiert.
  - `@Capabilities.FilterFunctions: ['tolower']`: Filter ohne Beachtung von Groß-/Kleinschreibung.

## Fiori Design Guidelines

- Floorplan: List Report und Object Page mit Standard-Navigation; Status und Gesamtbetrag im Header.
- Message Handling: Fehler kommen mit Feld-Target, Fiori Elements markiert das Feld und zeigt die Meldung im Message-Popover.
- Responsivität und Barrierefreiheit: nur Standard-Controls von Fiori Elements, alle Felder mit Label, Status nicht nur über Farbe, sondern auch über Text und Icon.
- Genehmigen/Ablehnen als abschließende Aktionen im Footer der Object Page, in der Liste in der Tabellen-Toolbar.
- Ablehnen wird vorher bestätigt (`@Common.IsActionCritical`).
- Status mit semantischen Farben: offen (orange), genehmigt (grün), abgelehnt (rot).
- Beträge mit Währung, formatiert nach Sprache (`@Measures.ISOCurrency`).
- Die Beschreibung steht nur auf der Object Page, nicht in der Liste, damit die Tabelle kompakt bleibt.

## Bekannte Einschränkungen

- Keine Authentifizierung und Rollen (nicht gefordert): jeder darf genehmigen, „Angefordert von“ ist Freitext. Produktiv: `@restrict` mit Rollen Requester/Approver, Anforderer aus dem angemeldeten Benutzer.
- Änderungen gehen beim Neustart verloren (In-Memory-Datenbank, siehe oben).
- Tests prüfen die OData-API, nicht die UI.

## Zeitaufwand (geschätzt)

| Phase | Zeit |
|---|---|
| Aufgabe analysieren, Recherche, Planung | 30 min |
| Setup, Datenmodell, Beispieldaten | 30 min |
| Service und Geschäftslogik | 40 min |
| Fiori-App und Annotationen | 45 min |
| Übersetzung, UI-Feinschliff | 30 min |
| Tests | 20 min |
| README | 20 min |
| **Gesamt** | **~3 h 35 min** |
