page 70025 "QIX Beltek Invoice Subform"
{
    Caption = 'Beltek Invoice Subform';
    PageType = ListPart;
    SourceTable = "QIX Beltek Invoice Line";

    layout
    {
        area(content)
        {
            repeater(Control1102631000)
            {
                ShowCaption = false;
                field("Item No."; "Item No.")
                {
                    ApplicationArea = All;
                }
                field(Quantity; Quantity)
                {
                    ApplicationArea = All;
                }
                field(Description; Description)
                {
                    ApplicationArea = All;
                }
                field("Unit Price"; "Unit Price")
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

