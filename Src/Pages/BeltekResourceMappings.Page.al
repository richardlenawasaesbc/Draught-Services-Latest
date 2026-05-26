page 70038 "QIX Beltek Resource Mappings"
{
    Caption = 'Route Admin. Resource Mappings';
    PageType = List;
    SourceTable = "QIX Beltek Resource Mapping";
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field("Resource Code"; "Resource Code")
                {
                    ApplicationArea = All;
                }
                field("Alt. Resource Code"; "Alt. Resource Code")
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

