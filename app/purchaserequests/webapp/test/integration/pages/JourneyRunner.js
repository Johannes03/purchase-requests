sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"purchaserequests/test/integration/pages/PurchaseRequestsList.gen",
	"purchaserequests/test/integration/pages/PurchaseRequestsObjectPage.gen"
], function (JourneyRunner, PurchaseRequestsListGenerated, PurchaseRequestsObjectPageGenerated) {
    'use strict';

    const runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('purchaserequests') + '/test/flp.html#app-preview',
        pages: {
			onThePurchaseRequestsListGenerated: PurchaseRequestsListGenerated,
			onThePurchaseRequestsObjectPageGenerated: PurchaseRequestsObjectPageGenerated
        },
        async: true
    });

    return runner;
});

