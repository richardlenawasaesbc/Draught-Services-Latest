table 70035 "QIX Beltek Resource Mapping"
{
    Caption = 'Beltek Resource Mapping';
    DrillDownPageID = "QIX Beltek Resource Mappings";
    LookupPageID = "QIX Beltek Resource Mappings";

    fields
    {
        field(10; "Resource Code"; Code[20])
        {
            Caption = 'Resource Code';
            NotBlank = true;
            TableRelation = Resource;
        }
        field(20; "Alt. Resource Code"; Code[20])
        {
            Caption = 'Alt. Resource Code';
            NotBlank = true;
        }
    }

    keys
    {
        key(Key1; "Resource Code", "Alt. Resource Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

