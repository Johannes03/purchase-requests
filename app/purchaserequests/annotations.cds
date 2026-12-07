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
            Action: 'PurchaseRequestService.approve',
            Label : '{i18n>Approve}',
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PurchaseRequestService.reject',
            Label : '{i18n>Reject}',
        },
    ],

    // Object page: footer buttons (Determining = finishing actions)
    UI.Identification            : [
        {
            $Type      : 'UI.DataFieldForAction',
            Action     : 'PurchaseRequestService.approve',
            Label      : '{i18n>Approve}',
            Determining: true,
        },
        {
            $Type      : 'UI.DataFieldForAction',
            Action     : 'PurchaseRequestService.reject',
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
                $Type: 'UI.DataField',
                Value: currency,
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
    unitPrice   @title: '{i18n>UnitPrice}';
    totalAmount @title: '{i18n>TotalAmount}';
    currency    @title: '{i18n>Currency}';

    // Status: show the name instead of the code, filter as dropdown
    status      @title                 : '{i18n>Status}'
                @Common.Text           : status.name
                @Common.TextArrangement: #TextOnly
                @Common.ValueListWithFixedValues;

} actions {
    // Reload status after the action; needed because CAP ignores $expand in action responses
    approve @Common.SideEffects: {
        TargetProperties: ['in/status_code'],
        TargetEntities  : ['in/status'],
    };
    reject  @Common.SideEffects: {
        TargetProperties: ['in/status_code'],
        TargetEntities  : ['in/status'],
    };
};
