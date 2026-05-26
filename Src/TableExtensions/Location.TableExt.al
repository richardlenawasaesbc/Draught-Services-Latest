tableextension 50011 "QIX Location" extends Location
{
    // QIX-001607 - 20151207CST: add field "Generic Location"
    Caption = 'Location';
    fields
    {
        field(50101; "QIX Generic Location"; Boolean)
        {
            Caption = 'Generic Location';
            Description = 'QIX-001607CST';
        }
    }
}

