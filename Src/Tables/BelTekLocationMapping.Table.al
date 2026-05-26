table 70019 "QIX BelTek Location Mapping"
{
    Caption = 'BelTek Location Mapping';
    DrillDownPageID = "QIX BelTek Location Mappings";
    LookupPageID = "QIX BelTek Location Mappings";

    fields
    {
        field(10; "Location Code"; Code[10])
        {
            Caption = 'Location Code';
            NotBlank = true;
            TableRelation = Location;

            trigger OnValidate()
            var
                lrecLocation: Record Location;
            begin
                if lrecLocation.Get("Location Code") then
                    Validate(Name, lrecLocation.Name)
                else
                    Validate(Name, '');
            end;
        }
        field(20; "Route Administrator Loc. Code"; Code[3])
        {
            Caption = 'Route Administrator Loc. Code';
            NotBlank = true;
        }
        field(30; Name; Text[100])
        {
            Caption = 'Name';
        }
        field(40; "Export Load"; Boolean)
        {
            Caption = 'Export Load';
        }
        field(50; "Load Exported"; Boolean)
        {
            Caption = 'Load Exported';
        }
    }

    keys
    {
        key(Key1; "Location Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

