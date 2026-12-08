using PurchaseRequestService as service from '../../srv/service';

// UI annotations for PurchaseRequests
// @( ... ):     entity level (list, filters, object page)
// { ... }:      field level (labels, status display)
// actions { }:  action behavior (UI refresh)
annotate service.PurchaseRequests with @(

    // Object page header: object type and title
    UI.HeaderInfo                : {
        TypeName      : '{i18n>PurchaseRequest}',
        TypeNamePlural: '{i18n>PurchaseRequests}',
        Title         : {
            $Type: 'UI.DataField',
            Value: title,
        },
        Description   : {
            $Type: 'UI.DataField',
            Value: requestedBy,
        },
    },

    // Object page header: key figures next to the title
    UI.HeaderFacets              : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'StatusFacet',
            Target: '@UI.DataPoint#status',
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'TotalAmountFacet',
            Target: '@UI.DataPoint#totalAmount',
        },
    ],
    UI.DataPoint #status         : {
        $Type      : 'UI.DataPointType',
        Value      : status_code,
        Title      : '{i18n>Status}',
        Criticality: status.criticality,
    },
    UI.DataPoint #totalAmount    : {
        $Type: 'UI.DataPointType',
        Value: totalAmount,
        Title: '{i18n>TotalAmount}',
    },

    // Hide Edit/Delete for final statuses (backend also rejects them, see assertOpen)
    UI.UpdateHidden              : ($self.status.code <> 'OPEN'),
    UI.DeleteHidden              : ($self.status.code <> 'OPEN'),

    // Recalculate the total when quantity or unit price changes (backend: calculateTotal)
    Common.SideEffects #totalAmount: {
        SourceProperties: [
            quantity,
            unitPrice,
        ],
        TargetProperties: ['totalAmount'],
    },

    // List report: filter bar
    UI.SelectionFields           : [
        status_code,
        requestedBy,
    ],

    // List report: table columns (description omitted to keep the table compact)
    UI.LineItem                  : [
        {
            $Type: 'UI.DataField',
            Value: title,
        },
        {
            $Type: 'UI.DataField',
            Value: requestedBy,
        },
        {
            $Type: 'UI.DataField',
            Value: createdAt, // label comes from @sap/cds/common (managed)
        },
        {
            $Type: 'UI.DataField',
            Value: quantity,
        },
        {
            $Type: 'UI.DataField',
            Value: unitPrice,
        },
        {
            $Type: 'UI.DataField',
            Value: totalAmount,
        },
        {
            $Type      : 'UI.DataField',
            Value      : status_code,
            Criticality: status.criticality, // color from code list data
        },
        // Table toolbar buttons, enabled after selecting a row
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PurchaseRequestService.approveRequest',
            Label : '{i18n>Approve}',
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PurchaseRequestService.rejectRequest',
            Label : '{i18n>Reject}',
        },
    ],

    // Object page: footer buttons (Determining = finishing actions)
    UI.Identification            : [
        {
            $Type      : 'UI.DataFieldForAction',
            Action     : 'PurchaseRequestService.approveRequest',
            Label      : '{i18n>Approve}',
            Determining: true,
        },
        {
            $Type      : 'UI.DataFieldForAction',
            Action     : 'PurchaseRequestService.rejectRequest',
            Label      : '{i18n>Reject}',
            Determining: true,
        },
    ],

    // Object page: fields of the "General Information" section
    UI.FieldGroup #GeneratedGroup: {
        $Type: 'UI.FieldGroupType',
        Data : [
            {
                $Type: 'UI.DataField',
                Value: title,
            },
            {
                $Type: 'UI.DataField',
                Value: description,
            },
            {
                $Type: 'UI.DataField',
                Value: requestedBy,
            },
            {
                $Type: 'UI.DataField',
                Value: createdAt,
            },
            {
                $Type: 'UI.DataField',
                Value: quantity,
            },
            {
                $Type: 'UI.DataField',
                Value: unitPrice,
            },
            {
                $Type: 'UI.DataField',
                Value: totalAmount,
            },
            {
                $Type      : 'UI.DataField',
                Value      : status_code,
                Criticality: status.criticality,
            },
        ],
    },

    // Object page: sections, each pointing to a field group
    UI.Facets                    : [{
        $Type : 'UI.ReferenceFacet',
        ID    : 'GeneratedFacet1',
        Label : '{i18n>GeneralInformation}',
        Target: '@UI.FieldGroup#GeneratedGroup',
    }, ],

) {
    // Labels: defined once per field, used in list, object page and filters
    title       @title: '{i18n>Title}';
    description @title                 : '{i18n>Description}'
                @UI.MultiLineText; // multi-line input
    requestedBy @title: '{i18n>RequestedBy}';
    quantity    @title: '{i18n>Quantity}';
    // Amounts: shown with currency and formatted per locale
    unitPrice   @title: '{i18n>UnitPrice}'
                @Measures.ISOCurrency: currency;
    totalAmount @title: '{i18n>TotalAmount}'
                @Measures.ISOCurrency: currency;
    currency    @title: '{i18n>Currency}';

    // Status: show the name instead of the code, filter as dropdown
    status      @title                 : '{i18n>Status}'
                @Common.Text           : status.name
                @Common.TextArrangement: #TextOnly
                @Common.ValueListWithFixedValues;

} actions {
    // Side effects: reload status after the action (CAP ignores $expand in action responses)
    // OperationAvailable: enabled only for OPEN requests and not in edit mode (draft)
    // $edmJson needed because IsActiveEntity is added by draft and unknown to the CDS compiler
    approveRequest @Common.SideEffects     : {
                       TargetProperties: ['in/status_code'],
                       TargetEntities  : ['in/status'],
                   }
                   @Core.OperationAvailable: {$edmJson: {$And: [
                       {$Eq: [{$Path: 'in/status_code'}, 'OPEN']},
                       {$Path: 'in/IsActiveEntity'},
                   ]}};
    rejectRequest  @Common.SideEffects     : {
                       TargetProperties: ['in/status_code'],
                       TargetEntities  : ['in/status'],
                   }
                   @Core.OperationAvailable: {$edmJson: {$And: [
                       {$Eq: [{$Path: 'in/status_code'}, 'OPEN']},
                       {$Path: 'in/IsActiveEntity'},
                   ]}}
                   // Final and not reversible: ask for confirmation first
                   @Common.IsActionCritical: true;
};

// Status code list: value help shows only the translated name, not the technical code
annotate service.StatusCodes with {
    code @title                 : '{i18n>Status}'
         @Common.Text           : name
         @Common.TextArrangement: #TextOnly;
};

// Service level: case-insensitive filtering in the filter bar
annotate service with @Capabilities.FilterFunctions: ['tolower'];
