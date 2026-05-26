page 70036 "QIX Beltek GRN Line Subform"
{
    Caption = 'Beltek GRN Line Subform';
    PageType = ListPart;
    SourceTable = "QIX Beltek GRN Line";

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
                field(Description; Description)
                {
                    ApplicationArea = All;
                }
                field(Quantity; Quantity)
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

