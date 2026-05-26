page 70022 "QIX Beltek Category Code Map."
{
    Caption = 'Route Admin. Category Code Mappings';
    PageType = List;
    SourceTable = "QIX Beltek Category Code Map.";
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
                field("Category Code"; "Category Code")
                {
                    ApplicationArea = All;
                }
                field("Route Admin. Category Code"; "Route Admin. Category Code")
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

