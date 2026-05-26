page 70021 "QIX BelTek Salesperson Map."
{
    Caption = 'Route Admin. Salesperson Mappings';
    PageType = List;
    SourceTable = "QIX BelTek Salesperson Mapping";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field("Salesperson Code"; "Salesperson Code")
                {
                    ApplicationArea = All;
                }
                field("Route Admin. Salesperson Code"; "Route Admin. Salesperson Code")
                {
                    ApplicationArea = All;
                }
                field("Route Admin. Branch Code"; "Route Admin. Branch Code")
                {
                    ApplicationArea = All;
                }
                field(Name; Name)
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

