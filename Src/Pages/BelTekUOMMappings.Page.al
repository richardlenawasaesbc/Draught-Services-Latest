page 70019 "QIX BelTek UOM Mappings"
{
    Caption = 'Route Admin. UOM Mappings';
    PageType = List;
    SourceTable = "QIX BelTek UOM Mapping";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1000000000)
            {
                ShowCaption = false;
                field("Unit of Measure Code"; "Unit of Measure Code")
                {
                    ApplicationArea = All;
                }
                field("Route Administrator UOM Code"; "Route Administrator UOM Code")
                {
                    ApplicationArea = All;
                }
                field(Description; Description)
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

