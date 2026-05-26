table 70020 "QIX BelTek Salesperson Mapping"
{
    Caption = 'BelTek Salesperson Mapping';
    DrillDownPageID = "QIX BelTek Salesperson Map.";
    LookupPageID = "QIX BelTek Salesperson Map.";

    fields
    {
        field(10; "Salesperson Code"; Code[20])
        {
            Caption = 'Salesperson Code';
            NotBlank = true;
            TableRelation = "Salesperson/Purchaser";

            trigger OnValidate()
            begin
                grecIntSetup.Get('');
                if grecSalesperson.Get("Salesperson Code") then
                    Validate(Name, grecSalesperson.Name)
                else
                    Validate(Name, '');

                case StrLen("Salesperson Code") of
                    1:
                        begin
                            Validate("Route Admin. Salesperson Code", Format(grecIntSetup."Salesperson Mask")
                                                              + '00'
                                                              + Format("Salesperson Code"));
                        end;
                    2:
                        begin
                            Validate("Route Admin. Salesperson Code", Format(grecIntSetup."Salesperson Mask")
                                                              + '0'
                                                              + Format("Salesperson Code"));
                        end;
                    3:
                        begin
                            Validate("Route Admin. Salesperson Code", Format(grecIntSetup."Salesperson Mask")
                                                              + Format("Salesperson Code"));
                        end;
                end;
            end;
        }
        field(20; "Route Admin. Salesperson Code"; Code[8])
        {
            Caption = 'Route Admin. Salesperson Code';
            NotBlank = true;
        }
        field(30; Name; Text[50])
        {
            Caption = 'Name';
        }
        field(40; "Route Admin. Branch Code"; Code[5])
        {
            Caption = 'Route Admin. Branch Code';
        }
    }

    keys
    {
        key(Key1; "Salesperson Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    var
        grecSalesperson: Record "Salesperson/Purchaser";
        grecIntSetup: Record "QIX Integration Setup";
}

