table 50000 "QIX Picker"
{
    // AXVBDS00014 - Picker table
    //   20041203 - Table added.

    Caption = 'Picker';
    DrillDownPageID = "QIX Pickers";
    LookupPageID = "QIX Pickers";

    fields
    {
        field(1; "Code"; Code[10])
        {
            Caption = 'Code';
        }
        field(2; Description; Text[30])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(Key1; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

