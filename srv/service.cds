using { capDemo as my } from '../db/schema.cds';

@path : '/service/capDemoService'
service capDemoService
{
    @cds.redirection.target
    @odata.draft.enabled
    entity User as
        projection on my.User;
}

annotate capDemoService with @requires :
[
    'authenticated-user'
];
