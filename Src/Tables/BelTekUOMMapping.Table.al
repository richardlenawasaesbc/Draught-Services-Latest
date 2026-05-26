table 70018 "QIX BelTek UOM Mapping"
{
    Caption = 'BelTek UOM Mapping';
    DrillDownPageID = "QIX BelTek UOM Mappings";
    LookupPageID = "QIX BelTek UOM Mappings";

    fields
    {
        field(10; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
            NotBlank = true;
            TableRelation = "Unit of Measure";

            trigger OnValidate()
            begin
                if grecUOM.Get("Unit of Measure Code") then
                    Validate(Description, grecUOM.Description);
            end;
        }
        field(20; "Route Administrator UOM Code"; Code[4])
        {
            Caption = 'Route Administrator UOM Code';
            NotBlank = true;
        }
        field(30; Description; Text[50])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(Key1; "Unit of Measure Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    var
        grecUOM: Record "Unit of Measure";
}

