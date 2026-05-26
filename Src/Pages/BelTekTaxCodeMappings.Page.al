page 70018 "QIX BelTek Tax Code Mappings"
{
    Caption = 'Route Admin. Tax Code Mappings';
    PageType = List;
    SourceTable = "QIX BelTek Tax Code Mapping";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1000000000)
            {
                ShowCaption = false;
                field("Tax Area Code"; "Tax Area Code")
                {
                    ApplicationArea = All;
                }
                field("Route Administrator Tax Code"; "Route Administrator Tax Code")
                {
                    ApplicationArea = All;
                }
                field("Route Admin. Tax Group No."; "Route Admin. Tax Group No.")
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

