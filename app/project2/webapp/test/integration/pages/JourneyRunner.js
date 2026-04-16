sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"project2/test/integration/pages/UserMain"
], function (JourneyRunner, UserMain) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('project2') + '/test/flpSandbox.html#project2-tile',
        pages: {
			onTheUserMain: UserMain
        },
        async: true
    });

    return runner;
});

