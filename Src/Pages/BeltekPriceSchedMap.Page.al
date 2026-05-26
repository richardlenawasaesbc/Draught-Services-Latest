page 70023 "QIX Beltek Price Sched. Map."
{
    Caption = 'Route Admin. Price Schedule Mappings';
    PageType = List;
    SourceTable = "QIX Beltek Price Sched. Map.";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field(Type; Type)
                {
                    ApplicationArea = All;
                }
                field("Price Group"; "Price Group")
                {
                    ApplicationArea = All;
                }
                field("Route Admin. Price Schedule"; "Route Admin. Price Schedule")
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

