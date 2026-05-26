page 70020 "QIX BelTek Location Mappings"
{
    Caption = 'Route Admin. Location Mappings';
    PageType = List;
    SourceTable = "QIX BelTek Location Mapping";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field("Location Code"; "Location Code")
                {
                    ApplicationArea = All;
                }
                field("Route Administrator Loc. Code"; "Route Administrator Loc. Code")
                {
                    ApplicationArea = All;
                }
                field(Name; Name)
                {
                    ApplicationArea = All;
                }
                field("Export Load"; "Export Load")
                {
                    ApplicationArea = All;
                }
                field("Load Exported"; "Load Exported")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
    }
}

