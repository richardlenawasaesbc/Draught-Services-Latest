page 70017 "QIX BelTek Payment Terms Map."
{
    Caption = 'Route Admin. Payment Terms Mapping';
    PageType = List;
    SourceTable = "QIX BelTek Payment Terms Map.";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1000000000)
            {
                ShowCaption = false;
                field("Payment Terms Code"; "Payment Terms Code")
                {
                    ApplicationArea = All;
                }
                field("Route Administrator Terms Code"; "Route Administrator Terms Code")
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

