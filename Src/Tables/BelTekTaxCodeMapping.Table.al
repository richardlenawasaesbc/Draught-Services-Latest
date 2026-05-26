table 70017 "QIX BelTek Tax Code Mapping"
{
    Caption = 'BelTek Tax Code Mapping';
    DrillDownPageID = "QIX BelTek Tax Code Mappings";
    LookupPageID = "QIX BelTek Tax Code Mappings";

    fields
    {
        field(10; "Route Administrator Tax Code"; Code[3])
        {
            Caption = 'Route Administrator Tax Code';
            NotBlank = true;
        }
        field(20; "Tax Area Code"; Code[20])
        {
            Caption = 'Tax Area Code';
            NotBlank = true;
            TableRelation = "Tax Area";

            trigger OnValidate()
            begin
                if grecTaxAreaCode.Get("Tax Area Code") then
                    Validate(Description, grecTaxAreaCode.Description);
            end;
        }
        field(25; "Route Admin. Tax Group No."; Integer)
        {
            Caption = 'Route Admin. Tax Group No.';
        }
        field(30; Description; Text[30])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(Key1; "Tax Area Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    var
        grecTaxAreaCode: Record "Tax Area";
}

