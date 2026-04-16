using capDemoService as service from '../../srv/service';
annotate service.User with @(
    // List Report用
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

    // Object Page（詳細画面）用
    UI.FieldGroup #General : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'ユーザーID',
                Value : userid,
            },
            {
                $Type : 'UI.DataField',
                Label : 'ユーザー名',
                Value : username,
            },
        ],
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'GeneralInfo',
            Label : 'ユーザー情報',
            Target : '@UI.FieldGroup#General',
        },
    ],
);

