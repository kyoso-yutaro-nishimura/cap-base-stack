using capDemoService as service from '../../srv/service';
annotate service.User with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'userid',
                Value : userid,
            },
            {
                $Type : 'UI.DataField',
                Label : 'username',
                Value : username,
            },
        ],
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'GeneratedFacet1',
            Label : 'General Information',
            Target : '@UI.FieldGroup#GeneratedGroup',
        },
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'userid',
            Value : userid,
        },
        {
            $Type : 'UI.DataField',
            Label : 'username',
            Value : username,
        },
    ],
);

