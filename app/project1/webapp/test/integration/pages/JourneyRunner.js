sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"project1/test/integration/pages/UserList",
	"project1/test/integration/pages/UserObjectPage"
], function (JourneyRunner, UserList, UserObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('project1') + '/test/flpSandbox.html#project1-tile',
        pages: {
			onTheUserList: UserList,
			onTheUserObjectPage: UserObjectPage
        },
        async: true
    });

    return runner;
});

